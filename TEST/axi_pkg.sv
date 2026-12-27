package axi_pkg;

import uvm_pkg::*;
`include "uvm_macros.svh"

`include "axi_xtn.sv"
`include "axi_master_config.sv"
`include "axi_slave_config.sv"
`include "axi_env_config.sv"
`include "axi_master_driver.sv"
`include "axi_slave_driver.sv"
`include "axi_master_monitor.sv"
`include "axi_slave_monitor.sv"
`include "axi_master_sequencer.sv"
`include "axi_slave_sequencer.sv"
`include "axi_master_seqs.sv"
`include "axi_slave_seqs.sv"
`include "axi_master_agt.sv"
`include "axi_slave_agt.sv"
`include "master_agt_top.sv"
`include "slave_agt_top.sv"
`include "axi_virt_sequencer.sv"
`include "axi_virt_seqs.sv"
`include "axi_scoreboard.sv"
`include "axi_env.sv"
`include "axi_test.sv"

endpackage
