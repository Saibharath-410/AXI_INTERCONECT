class axi_env extends uvm_env;
`uvm_component_utils(axi_env)

master_agt_top master_top;
slave_agt_top slave_top;

axi_virt_sequencer v_seqr;
scoreboard sb;

axi_env_config axi_env_cfg;

function new(string name = "axi_env",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	if(!uvm_config_db #(axi_env_config)::get(this,"","axi_env_config",axi_env_cfg))
		`uvm_fatal(get_type_name(),"cant get env config from test")

	if(axi_env_cfg.has_master_agt)
		master_top = master_agt_top::type_id::create("master_top",this);

	if(axi_env_cfg.has_slave_agt)
		slave_top = slave_agt_top::type_id::create("slave_top",this);

	if(axi_env_cfg.has_scoreboard)	
		sb = scoreboard::type_id::create("sb",this);

	if(axi_env_cfg.has_virtual_seqr)
		v_seqr = axi_virt_sequencer::type_id::create("v_seqr",this);
		
	super.build_phase(phase);
endfunction

function void connect_phase(uvm_phase phase);
super.connect_phase(phase);

if(axi_env_cfg.has_scoreboard)
begin
	foreach(master_top.master_agt[i])
		master_top.master_agt[i].master_mon.mp.connect(sb.mst_fifo_h[i].analysis_export);

	foreach(slave_top.slave_agt[i])
		slave_top.slave_agt[i].slave_mon.mp.connect(sb.slv_fifo_h[i].analysis_export);
end
endfunction
	
endclass
