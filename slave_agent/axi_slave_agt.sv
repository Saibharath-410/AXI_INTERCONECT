class axi_slave_agt extends uvm_agent;
`uvm_component_utils(axi_slave_agt)

axi_slave_config m_cfg;

axi_slave_driver slave_drv;
axi_slave_monitor slave_mon;
axi_slave_sequencer slave_seqr;

function new(string name = "axi_slave_agt",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);

	if(!uvm_config_db #(axi_slave_config)::get(this,"","axi_slave_config",m_cfg))
		`uvm_fatal(get_type_name(),"cant get slave config from env")

	slave_mon=axi_slave_monitor::type_id::create("slave_mon",this);
	
	if(m_cfg.is_active==UVM_ACTIVE)
	begin
		slave_drv=axi_slave_driver::type_id::create("slave_drv",this);
		slave_seqr=axi_slave_sequencer::type_id::create("slave_seqr",this);
	end
endfunction

function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	if(m_cfg.is_active==UVM_ACTIVE)
	begin
		slave_drv.seq_item_port.connect(slave_seqr.seq_item_export);
	end
endfunction

endclass

