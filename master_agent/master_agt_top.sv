class master_agt_top extends uvm_env;
`uvm_component_utils(master_agt_top)

axi_env_config axi_env_cfg;

axi_master_agt master_agt[];

function new(string name = "master_agt_top",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	if(!uvm_config_db #(axi_env_config)::get(this,"","axi_env_config",axi_env_cfg))
		`uvm_fatal(get_type_name(),"cant get env config from test")

	master_agt = new[axi_env_cfg.no_of_master_agt];

	foreach(master_agt[i])
	begin
		uvm_config_db #(axi_master_config)::set(this,$sformatf("master_agt[%0d]*",i),"axi_master_config",axi_env_cfg.master_cfg[i]);
		
		master_agt[i] = axi_master_agt::type_id::create($sformatf("master_agt[%0d]",i), this);
	end
endfunction

endclass


