class apb_monitor extends uvm_monitor;

        //Factory registration
        `uvm_component_utils (apb_monitor)

        virtual apb_if.APB_MON_MP vif;

        apb_agent_config apb_cfg;

        //Analysis port to send the data to SB
        uvm_analysis_port #(apb_trans) monitor_port;

//        apb_trans xtn;

        extern function new(string name="APB_MONITOR",uvm_component parent);
        extern function void build_phase(uvm_phase phase);
        extern function void connect_phase(uvm_phase phase);
        extern task run_phase(uvm_phase phase);
        extern task collect_data;
	extern function void report_phase(uvm_phase phase);

endclass

//---------Constructor----------//
function apb_monitor::new(string name="APB_MONITOR",uvm_component parent);
        super.new(name,parent);
        monitor_port=new("monitor_port",this);
endfunction

//-------Build Phase----------//
function void apb_monitor::build_phase(uvm_phase phase);
	super.build_phase(phase);
        if(!uvm_config_db #(apb_agent_config)::get(this,"","apb_agent_config",apb_cfg))
                `uvm_fatal("MONITOR","cannot get config data");
        
endfunction

function void apb_monitor::connect_phase(uvm_phase phase);
  //      super.connect_phase(phase);
	vif=apb_cfg.vif;
endfunction

task apb_monitor::run_phase(uvm_phase phase);

forever 
	begin 
	collect_data();
	end
endtask

task apb_monitor::collect_data();

	apb_trans t_h;
	t_h = apb_trans::type_id::create("t_h");
	wait(vif.APB_MON_CB.PEnable)
	t_h.Paddr = vif.APB_MON_CB.PAddr;
	t_h.Pwrite = vif.APB_MON_CB.PWrite;
	t_h.Pselx = vif.APB_MON_CB.Pselx;
	if(vif.APB_MON_CB.PWrite == 1)
		t_h.Pwdata = vif.APB_MON_CB.PWdata;
	else
		t_h.Prdata = vif.APB_MON_CB.Prdata;
		@(vif.APB_MON_CB);
	apb_cfg.mon_data_count++;
	monitor_port.write(t_h);
	`uvm_info("AHB_Monitor",$sformatf("printing from monitor \n %s", t_h.sprint()),UVM_LOW)
	
endtask

function void apb_monitor::report_phase(uvm_phase phase);
        `uvm_info(get_type_name(), $sformatf("Report: APB  monitor collect %0d transactions", apb_cfg.mon_data_count),UVM_LOW)
endfunction



