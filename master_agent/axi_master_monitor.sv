class axi_master_monitor extends uvm_monitor;
	`uvm_component_utils(axi_master_monitor)
	
	virtual axi_mif.MST_MON vif;
	axi_master_config ms_cfg;
	uvm_analysis_port #(axi_xtn) mp;

	axi_xtn xtn,xtn1,xtn2,xtn3,xtn4;
	axi_xtn q1[$], q2[$];
	semaphore sem_wac = new(1);//write address
	semaphore sem_wadd = new();//write address dependency
	semaphore sem_wdc = new(1);//write data
	semaphore sem_wrc = new(1);//write response
	semaphore sem_drdc = new();//write data dependency
	semaphore sem_radd = new();//read address dependency
	semaphore sem_rac = new(1);//read address
	semaphore sem_rdc = new(1);//read data
	
	function new(string name="axi_master_monitor",uvm_component parent);
		super.new(name,parent);
		mp = new("mp",this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db#(axi_master_config)::get(this,"","axi_master_config",ms_cfg))
			`uvm_fatal(get_type_name(),"get the fatal")
	endfunction



	function void connect_phase(uvm_phase phase);
		vif = ms_cfg.vif;
	endfunction


	task run_phase(uvm_phase phase);
		forever
			collect_data();
	endtask


	task collect_data();
	fork
		begin
			sem_wac.get(1);
			collect_waddr();
			sem_wac.put(1);
			sem_wadd.put(1);
		end

		begin
			sem_wadd.get(1);
			sem_wdc.get(1);
			collect_wdata(q1.pop_front());
			sem_drdc.put(1);
			sem_wdc.put(1);
		end

		begin
			sem_drdc.put(1);
			sem_wrc.put(1);
			collect_wresp();
			sem_wrc.put(1);
		end

		begin
			sem_rac.get(1);
			collect_raddr();
			sem_radd.put(1);
			sem_rac.put(1);
		end

		begin
			sem_radd.get(1);
			sem_rdc.get(1);
			collect_rdata(q2.pop_front());
			sem_rdc.put(1);
		end
	join_any
	endtask


	task collect_waddr();

		xtn = axi_xtn::type_id::create("xtn");

		wait(vif.mst_mon_cb.AWVALID && vif.mst_mon_cb.AWREADY)
			xtn.AWVALID = vif.mst_mon_cb.AWVALID;
			xtn.AWADDR = vif.mst_mon_cb.AWADDR;
			xtn.AWSIZE = vif.mst_mon_cb.AWSIZE;
			xtn.AWID = vif.mst_mon_cb.AWID;
			xtn.AWLEN = vif.mst_mon_cb.AWLEN;
			xtn.AWBURST = vif.mst_mon_cb.AWBURST;
			q1.push_back(xtn);

			`uvm_info(get_type_name(),$sformatf("Printing from waddr collect task %s",xtn.sprint()),UVM_LOW)
			mp.write(xtn);
			@(vif.mst_mon_cb);
	endtask


	task collect_wdata(axi_xtn xtnh);
	//	xtn1 = axi_xtn::type_id::create("xtn1");
		xtn1 = xtnh;
		xtn1.cal_addr();
		xtn1.WDATA = new[xtn1.AWLEN+1];
		xtn1.WSTRB = new[xtn1.WDATA.size()];
			foreach(xtn1.WDATA[i]) 
			begin
				wait(vif.mst_mon_cb.WVALID && vif.mst_mon_cb.WREADY)
				xtn1.WSTRB[i] = vif.mst_mon_cb.WSTRB;
				
					if(vif.mst_mon_cb.WSTRB == 15)
						xtn1.WDATA[i] = vif.mst_mon_cb.WDATA;

					if(vif.mst_mon_cb.WSTRB == 8)
						xtn1.WDATA[i] = vif.mst_mon_cb.WDATA[31:24];

					if(vif.mst_mon_cb.WSTRB == 4)
						xtn1.WDATA[i] = vif.mst_mon_cb.WDATA[23:16];

					if(vif.mst_mon_cb.WSTRB == 2)
						xtn1.WDATA[i] = vif.mst_mon_cb.WDATA[15:8];

					if(vif.mst_mon_cb.WSTRB == 1)
						xtn1.WDATA[i] = vif.mst_mon_cb.WDATA[7:0];

					if(vif.mst_mon_cb.WSTRB == 7)
						xtn1.WDATA[i] = vif.mst_mon_cb.WDATA[23:0];

					if(vif.mst_mon_cb.WSTRB == 14)
						xtn1.WDATA[i] = vif.mst_mon_cb.WDATA[31:0];

					if(vif.mst_mon_cb.WSTRB == 12)
						xtn1.WDATA[i] = vif.mst_mon_cb.WDATA[31:16];

					if(vif.mst_mon_cb.WSTRB == 3)
						xtn1.WDATA[i] = vif.mst_mon_cb.WDATA[15:0];

				xtn1.WID = vif.mst_mon_cb.WID;
				xtn1.WLAST = vif.mst_mon_cb.WLAST;
				xtn1.WVALID = vif.mst_mon_cb.WVALID;
				mp.write(xtn1);
				@(vif.mst_mon_cb);
			end
			
			`uvm_info(get_type_name(),$sformatf("Printing from wdata collect task %s",xtn1.sprint()),UVM_LOW)
	endtask


	task collect_wresp();
		
		xtn2= axi_xtn::type_id::create("xtn2");
		wait(vif.mst_mon_cb.BREADY && vif.mst_mon_cb.BVALID)
			xtn2.BRESP = vif.mst_mon_cb.BRESP;
			mp.write(xtn2);
			`uvm_info(get_type_name(),$sformatf("Printing from wresponse collect task %s",xtn3.sprint()),UVM_LOW)
			@(vif.mst_mon_cb);
	endtask


	task collect_raddr();

		xtn3 = axi_xtn::type_id::create("xtn3");

		wait(vif.mst_mon_cb.ARVALID && vif.mst_mon_cb.ARREADY)
			xtn3.ARVALID = vif.mst_mon_cb.ARVALID;
			xtn3.ARADDR = vif.mst_mon_cb.ARADDR;
			xtn3.ARSIZE = vif.mst_mon_cb.ARSIZE;
			xtn3.ARID = vif.mst_mon_cb.ARID;
			xtn3.ARLEN = vif.mst_mon_cb.ARLEN;
			xtn3.ARBURST = vif.mst_mon_cb.ARBURST;
			q2.push_back(xtn3);

			`uvm_info(get_type_name(),$sformatf("Printing from waddr collect task %s",xtn3.sprint()),UVM_LOW)
			mp.write(xtn3);
			@(vif.mst_mon_cb);
			
	endtask

	
	task collect_rdata(axi_xtn xtnh);

	//	xtn4 = axi_xtn::type_id::create("xtn4");
		xtn4 = xtnh;
		xtn4.cal_raddr();
		xtn4.RDATA = new[xtn4.ARLEN + 1];
		foreach(xtn4.RDATA[i]) 
		begin

			wait(vif.mst_mon_cb.RVALID && vif.mst_mon_cb.RREADY)

				xtn4.RDATA[i] = vif.mst_mon_cb.RDATA ;
				xtn4.RID = vif.mst_mon_cb.RID;
				xtn4.RRESP[i] = vif.mst_mon_cb.RRESP;
				xtn4.RLAST = vif.mst_mon_cb.RLAST;
				xtn4.RVALID = vif.mst_mon_cb.RVALID;
				xtn4.RREADY = vif.mst_mon_cb.RREADY;

		end

			`uvm_info(get_type_name(),$sformatf("Printing from wdata collect task %s",xtn4.sprint()),UVM_LOW)
		mp.write(xtn4);
		@(vif.mst_mon_cb);

	endtask
				
endclass



