class ahb_monitor extends uvm_monitor;
	
	//factory registration
	`uvm_component_utils (ahb_monitor)
	
	//interface
	virtual ahb_if.AHB_MON_MP vif;
	
//	ahb_trans xtn;

	ahb_agent_config ahb_cfg;
	
	//Analysis port to send the data to SB
	uvm_analysis_port #(ahb_trans) monitor_port;
	
	extern function new (string name = "ahb_monitor", uvm_component parent);
	extern function void build_phase (uvm_phase phase);
	extern function void connect_phase (uvm_phase phase);
	extern task run_phase(uvm_phase phase);
        extern task collect_data();
	extern function void report_phase(uvm_phase phase);
endclass

//-----------Constructor----------//
function ahb_monitor::new (string name = "ahb_monitor", uvm_component parent);
	super.new (name, parent);
	monitor_port = new("monitor_port", this);
endfunction

//-----------Build Phase---------//
function void ahb_monitor::build_phase (uvm_phase phase);
	super.build_phase(phase);
	
	if(!uvm_config_db #(ahb_agent_config)::get(this, "", "ahb_agent_config", ahb_cfg))
		`uvm_fatal("CONFIG","Cannot get() m_cfg from uvm_config_db. Have you set it?")
endfunction

//----------Connect Phase---------//
function void ahb_monitor::connect_phase (uvm_phase phase);
//	super.connect_phase(phase);
	
	//interface connection
	vif=ahb_cfg.vif;
	
endfunction

task ahb_monitor::run_phase(uvm_phase phase);
//wait(vif.AHB_MON_CB.HReadyout)
	forever 
		begin
			collect_data();
		end
endtask

task ahb_monitor::collect_data();
	
	ahb_trans t_h;
	t_h = ahb_trans::type_id::create("t_h");
	
	wait(vif.AHB_MON_CB.HReadyout && (vif.AHB_MON_CB.HTrans == 2'b10 || vif.AHB_MON_CB.HTrans == 2'b11))
	t_h.Haddr = vif.AHB_MON_CB.HAddr;
	t_h.Htrans = vif.AHB_MON_CB.HTrans;
	t_h.Hsize = vif.AHB_MON_CB.Hsize;
	t_h.Hwrite = vif.AHB_MON_CB.HWrite;
	t_h.Hburst = vif.AHB_MON_CB.Hburst;
	@(vif.AHB_MON_CB);
	wait(vif.AHB_MON_CB.HReadyout)
	if(vif.AHB_MON_CB.HWrite == 1'b1)
		t_h.Hwdata = vif.AHB_MON_CB.HWdata;
	else
		t_h.Hrdata = vif.AHB_MON_CB.Hrdata;
	//repeat(2)
	//@(vif.AHB_MON_CB);
	ahb_cfg.mon_data_count++;
	monitor_port.write(t_h);
	`uvm_info("AHB_Monitor",$sformatf("printing from monitor \n %s", t_h.sprint()),UVM_LOW)
$display($time);
endtask

function void ahb_monitor::report_phase(uvm_phase phase);
        `uvm_info(get_type_name(), $sformatf("Report: AHB  monitor collect %0d transactions", ahb_cfg.mon_data_count),UVM_LOW)
endfunction



