class slave_agt_top extends uvm_env;
`uvm_component_utils(slave_agt_top)

axi_env_config axi_env_cfg;

axi_slave_agt slave_agt[];

function new(string name = "slave_agt_top",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	if(!uvm_config_db #(axi_env_config)::get(this,"","axi_env_config",axi_env_cfg))
		`uvm_fatal(get_type_name(),"cant get env config from test")

	slave_agt = new[axi_env_cfg.no_of_slave_agt];

	foreach(slave_agt[i])
	begin
		uvm_config_db #(axi_slave_config)::set(this,$sformatf("slave_agt[%0d]*",i),"axi_slave_config",axi_env_cfg.slave_cfg[i]);
		
		slave_agt[i] = axi_slave_agt::type_id::create($sformatf("slave_agt[%0d]",i), this);
	end
endfunction

endclass
