class axi_test extends uvm_test;
`uvm_component_utils(axi_test)

axi_env axi_envh;
axi_env_config axi_env_cfg;

bit has_master_agt = 1;
bit has_slave_agt = 1;

int no_of_master_agt = 4;
int no_of_slave_agt = 4;

bit has_virtual_seqr = 1;
bit has_scoreboard = 1;

axi_master_config master_agt_cfg[];
axi_slave_config slave_agt_cfg[];

master_seq_fixed mseq;

function new(string name = "axi_test", uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	axi_env_cfg = axi_env_config::type_id::create("axi_env_cfg");
	
		if(has_master_agt)
			axi_env_cfg.master_cfg = new[no_of_master_agt];

		if(has_slave_agt)
			axi_env_cfg.slave_cfg = new[no_of_slave_agt];

		config_db();

		uvm_config_db #(axi_env_config)::set(this,"*","axi_env_config",axi_env_cfg);
	
		axi_envh = axi_env::type_id::create("axi_env",this);
endfunction

function void config_db();
	if(has_master_agt)
	begin
		master_agt_cfg = new[no_of_master_agt];
		
		foreach(master_agt_cfg[i])
		begin
			master_agt_cfg[i] = axi_master_config::type_id::create($sformatf("master_agt_cfg[%0d]",i));
			
			if(!uvm_config_db #(virtual axi_mif)::get(this,"",$sformatf("axi_mif_%0d",i),master_agt_cfg[i].vif))
				`uvm_fatal(get_type_name(),"cant get master virtual interface from top")

			master_agt_cfg[i].is_active = UVM_ACTIVE;

			axi_env_cfg.master_cfg[i] = master_agt_cfg[i];
		end
	end

	if(has_slave_agt)
	begin
		slave_agt_cfg = new[no_of_slave_agt];
		
		foreach(slave_agt_cfg[i])
		begin
			slave_agt_cfg[i] = axi_slave_config::type_id::create($sformatf("slave_agt_cfg[%0d]",i));
			
			if(!uvm_config_db #(virtual axi_sif)::get(this,"",$sformatf("axi_sif_%0d",i),slave_agt_cfg[i].vif))
				`uvm_fatal(get_type_name(),"cant get slave virtual interface from top")
			
			slave_agt_cfg[i].is_active = UVM_ACTIVE;

			axi_env_cfg.slave_cfg[i] = slave_agt_cfg[i];
		end
	end

	axi_env_cfg.has_master_agt = has_master_agt;
	axi_env_cfg.has_slave_agt = has_slave_agt;

	axi_env_cfg.no_of_master_agt = no_of_master_agt;
	axi_env_cfg.no_of_slave_agt = no_of_slave_agt;
	
	axi_env_cfg.has_virtual_seqr = has_virtual_seqr;
	axi_env_cfg.has_scoreboard = has_scoreboard;	
endfunction

function void end_of_elaboration_phase(uvm_phase phase);
	uvm_top.print_topology();
endfunction

//sample test
/*
task run_phase(uvm_phase phase);
	mseq = master_seq_fixed::type_id::create("mseq");

	phase.raise_objection(this);
	mseq.start(axi_envh.master_top.master_agt[0].master_seqr);
	#1000000;
	phase.drop_objection(this);
        #20;
endtask
*/
endclass

class test_fixed extends axi_test;
`uvm_component_utils(test_fixed)

master_seq_fixed seq,seq1,seq2,seq3;

bit[1:0] master_address=2'b00;
bit[1:0] slave_address=2'b00;

function new(string name="test_fixed",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	uvm_config_db#(bit[1:0])::set(this,"*","master_address",master_address);
	uvm_config_db#(bit[1:0])::set(this,"*","slave_address",slave_address);
endfunction

task run_phase(uvm_phase phase);
	super.run_phase(phase);
	phase.raise_objection(this);
	seq=master_seq_fixed::type_id::create("seq");
	seq1=master_seq_fixed::type_id::create("seq1");
	seq2=master_seq_fixed::type_id::create("seq2");
	seq3=master_seq_fixed::type_id::create("seq3");
	fork
		seq.start(axi_envh.master_top.master_agt[0].master_seqr);
		seq1.start(axi_envh.master_top.master_agt[1].master_seqr);
		seq2.start(axi_envh.master_top.master_agt[2].master_seqr);
		seq3.start(axi_envh.master_top.master_agt[3].master_seqr);
	join
	#50000;
	phase.drop_objection(this);
endtask
endclass

class test_incr extends axi_test;
`uvm_component_utils(test_incr)

master_seq_incr seq,seq1,seq3,seq2;

bit [1:0] master_address = 2'b00;
bit [1:0] slave_address = 2'b00;

function new(string name="test_incr",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	uvm_config_db#(bit[1:0])::set(this,"*","master_address",master_address);
	uvm_config_db#(bit[1:0])::set(this,"*","slave_address",slave_address);
endfunction

task run_phase(uvm_phase phase);
	super.run_phase(phase);
	phase.raise_objection(this);
	seq=master_seq_incr::type_id::create("seq");
	seq1=master_seq_incr::type_id::create("seq1");
	seq2=master_seq_incr::type_id::create("seq2");
	seq3=master_seq_incr::type_id::create("seq3");		
	fork
		seq.start(axi_envh.master_top.master_agt[0].master_seqr);
		seq1.start(axi_envh.master_top.master_agt[1].master_seqr);
		seq2.start(axi_envh.master_top.master_agt[2].master_seqr);
		seq3.start(axi_envh.master_top.master_agt[3].master_seqr);
	join
	#50;
	phase.drop_objection(this);
endtask
endclass

class test_wrap extends axi_test;
`uvm_component_utils(test_wrap)

master_seq_wrap seq,seq1,seq2,seq3;

bit [1:0] master_address = 2'b00;
bit [1:0] slave_address = 2'b00;

function new(string name="test_wrap",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	uvm_config_db#(bit[1:0])::set(this,"*","master_address",master_address);
	uvm_config_db#(bit[1:0])::set(this,"*","slave_address",slave_address);
endfunction

task run_phase(uvm_phase phase);
	super.run_phase(phase);
	phase.raise_objection(this);
	seq=master_seq_wrap::type_id::create("seq");
	seq1=master_seq_wrap::type_id::create("seq1");
	seq2=master_seq_wrap::type_id::create("seq2");
	seq3=master_seq_wrap::type_id::create("seq3");
	fork	
		seq.start(axi_envh.master_top.master_agt[0].master_seqr);
		seq1.start(axi_envh.master_top.master_agt[1].master_seqr);
		seq2.start(axi_envh.master_top.master_agt[2].master_seqr);
		seq3.start(axi_envh.master_top.master_agt[3].master_seqr);
	join
	#50;
	phase.drop_objection(this);
endtask
endclass

class test_random extends axi_test;
`uvm_component_utils(test_random)

master_seq_random seq,seq1,seq2,seq3;

bit[1:0]master_address,slave_address;

function new(string name="test_wrap",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	uvm_config_db#(bit[1:0])::set(this,"*","master_address",master_address);
	uvm_config_db#(bit[1:0])::set(this,"*","slave_address",slave_address);
endfunction

task run_phase(uvm_phase phase);
	super.run_phase(phase);
	phase.raise_objection(this);
	seq=master_seq_random::type_id::create("seq");
	seq1=master_seq_random::type_id::create("seq1");
	seq2=master_seq_random::type_id::create("seq2");
	seq3=master_seq_random::type_id::create("seq3");
	fork	
		seq.start(axi_envh.master_top.master_agt[0].master_seqr);
		seq1.start(axi_envh.master_top.master_agt[1].master_seqr);
		seq2.start(axi_envh.master_top.master_agt[2].master_seqr);
		seq3.start(axi_envh.master_top.master_agt[3].master_seqr);
	join
	
	#50;
	phase.drop_objection(this);
endtask
endclass
