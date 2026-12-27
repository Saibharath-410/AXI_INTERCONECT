class axi_master_seqs extends uvm_sequence#(axi_xtn);
	`uvm_object_utils(axi_master_seqs)

bit[1:0]master_address,slave_address;

function new(string name="axi_master_seqs");
	super.new(name);
endfunction
endclass

class master_seq_fixed extends axi_master_seqs;
	`uvm_object_utils(master_seq_fixed)

function new(string name="master_seq_fixed");
	super.new(name);
endfunction

task body();
//	super.body();

	if(!uvm_config_db#(bit[1:0])::get(null,get_full_name(),"master_address",master_address))
		`uvm_fatal("master_seq_fixed","unable to get master_addr in seqs,have you set it?")
	if(!uvm_config_db#(bit[1:0])::get(null,get_full_name(),"slave_address",slave_address))
		`uvm_fatal("master_seq_fixed","unable to get slave_addr in seqs,have you set it?")
	$display("the value of master address %p",master_address);

	repeat(5)
	begin
		req = axi_xtn::type_id::create("req");
		start_item(req);
		assert(req.randomize with {AWBURST == 0; ARBURST == 0; write_slave==master_address; read_slave==slave_address;});
		//assert(req.randomize with {AWADDR inside {[32'h00000000:32'h0fffffff]};AWBURST==0;ARBURST==0;});
		//assert(req.randomize with {AWADDR == 32'h1; ARADDR == 32'h1;AWBURST==1;ARBURST==1;});
		finish_item(req);
	end
endtask
endclass

class master_seq_incr extends axi_master_seqs;
	`uvm_object_utils(master_seq_incr)

bit[1:0]master_address,slave_address;

function new(string name="master_seq_incr");
	super.new(name);
endfunction

task body();
	//super.body();
	if(!uvm_config_db#(bit[1:0])::get(null,get_full_name(),"master_address",master_address))
		`uvm_fatal("master_seq_fixed","unable to get master_addr in seqs,have you set it?")
	if(!uvm_config_db#(bit[1:0])::get(null,get_full_name(),"slave_address",slave_address))
		`uvm_fatal("master_seq_fixed","unable to get slave_addr in seqs,have you set it?")
	$display("the value of master address %p",master_address);
	repeat(5)
	begin
		req = axi_xtn::type_id::create("req");
		start_item(req);
		assert(req.randomize with { AWBURST==1;ARBURST==1;write_slave inside {[0:3]};read_slave inside {[0:3]};})
		finish_item(req);
	end
endtask
endclass

class master_seq_wrap extends axi_master_seqs;
	`uvm_object_utils(master_seq_wrap)

bit[1:0]master_address,slave_address;

function new(string name="master_seq_wrap");
	super.new(name);
endfunction

task body();
	//super.body();
	if(!uvm_config_db#(bit[1:0])::get(null,get_full_name(),"master_address",master_address))
		`uvm_fatal("master_seq_fixed","unable to get master_addr in seqs,have you set it?")
	if(!uvm_config_db#(bit[1:0])::get(null,get_full_name(),"slave_address",slave_address))
		`uvm_fatal("master_seq_fixed","unable to get slave_addr in seqs,have you set it?")
	$display("the value of master address %p",master_address);
	repeat(5)
	begin
		req = axi_xtn::type_id::create("req");
		start_item(req);
		assert(req.randomize() with {AWBURST==2;ARBURST==2;})
		finish_item(req);
	end
endtask
endclass

class master_seq_random extends axi_master_seqs;
	`uvm_object_utils(master_seq_random)

bit[1:0]master_address,slave_address;

function new(string name="master_seq_random");
	super.new(name);
endfunction

task body();
//super.body();
	if(!uvm_config_db#(bit[1:0])::get(null,get_full_name(),"master_address",master_address))
		`uvm_fatal("master_seq_fixed","unable to get master_addr in seqs,have you set it?")
	if(!uvm_config_db#(bit[1:0])::get(null,get_full_name(),"slave_address",slave_address))
		`uvm_fatal("master_seq_fixed","unable to get slave_addr in seqs,have you set it?")
	$display("the value of master address %p",master_address);
	repeat(50)
	begin
		req = axi_xtn::type_id::create("req");
		start_item(req);
		assert(req.randomize())
		finish_item(req);
	end
endtask
endclass
