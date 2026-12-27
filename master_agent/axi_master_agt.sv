class axi_master_agt extends uvm_agent;
`uvm_component_utils(axi_master_agt)

axi_master_config m_cfg;

axi_master_driver master_drv;
axi_master_monitor master_mon;
axi_master_sequencer master_seqr;

function new(string name = "axi_master_agt",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);

	if(!uvm_config_db #(axi_master_config)::get(this,"","axi_master_config",m_cfg))
		`uvm_fatal(get_type_name(),"cant get master config from env")

	master_mon=axi_master_monitor::type_id::create("master_mon",this);
	
	if(m_cfg.is_active==UVM_ACTIVE)
	begin
		master_drv=axi_master_driver::type_id::create("master_drv",this);
		master_seqr=axi_master_sequencer::type_id::create("master_seqr",this);
	end
endfunction

function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	if(m_cfg.is_active==UVM_ACTIVE)
	begin
		master_drv.seq_item_port.connect(master_seqr.seq_item_export);
	end
endfunction

endclass

