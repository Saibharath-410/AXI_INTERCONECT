class axi_env_config extends uvm_object;
`uvm_object_utils(axi_env_config)

bit has_master_agt = 1;
bit has_slave_agt = 1;

int no_of_master_agt = 4;
int no_of_slave_agt = 4;

bit has_virtual_seqr = 1;
bit has_scoreboard = 1;

axi_master_config master_cfg[];
axi_slave_config slave_cfg[];

function new(string name = "axi_env_config");
	super.new(name);
endfunction

endclass
