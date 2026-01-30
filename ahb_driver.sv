class ahb_driver extends uvm_driver #(ahb_trans);
	
	//factory registration
	`uvm_component_utils (ahb_driver)
	
	//interface
	virtual ahb_if.AHB_DRV_MP vif;
	
//	ahb_trans xtn;

	ahb_agent_config ahb_cfg;
	
	extern function new (string name = "ahb_driver", uvm_component parent);
	extern function void build_phase (uvm_phase phase);
	extern function void connect_phase (uvm_phase phase);
	extern task run_phase(uvm_phase phase);
	extern task drive (ahb_trans t_h);
	extern function void report_phase(uvm_phase phase);
endclass

//-----------Constructor----------//
function ahb_driver::new (string name = "ahb_driver", uvm_component parent);
	super.new (name, parent);
endfunction: new

//-----------Build Phase---------//
function void ahb_driver::build_phase (uvm_phase phase);
	super.build_phase(phase);
	
	if(!uvm_config_db #(ahb_agent_config)::get(this, "", "ahb_agent_config", ahb_cfg))
	
		`uvm_fatal("CONFIG","Cannot get() m_cfg from uvm_config_db. Have you set it?")
endfunction

//----------Connect Phase---------//
function void ahb_driver::connect_phase (uvm_phase phase);
//	super.connect_phase(phase);
	
	//interface connection
	vif=ahb_cfg.vif;
	
endfunction

task ahb_driver::run_phase(uvm_phase phase);

	@(vif.AHB_DRV_CB);
	vif.AHB_DRV_CB.HResetn <= 1'b0;
	
//	repeat(3)
	@(vif.AHB_DRV_CB);
        vif.AHB_DRV_CB.HResetn <= 1'b1;	

	forever
	begin
		seq_item_port.get_next_item(req);
		drive(req);
		seq_item_port.item_done(); 
	end
endtask

task ahb_driver::drive(ahb_trans t_h);

	vif.AHB_DRV_CB.HWrite <= t_h.Hwrite;
	vif.AHB_DRV_CB.HTrans <= t_h.Htrans;
	vif.AHB_DRV_CB.Hburst <= t_h.Hburst;
	vif.AHB_DRV_CB.Hsize <= t_h.Hsize;
	vif.AHB_DRV_CB.HAddr <= t_h.Haddr;
	vif.AHB_DRV_CB.HReadyin <= 1'b1;
	
	@(vif.AHB_DRV_CB);
	wait(vif.AHB_DRV_CB.HReadyout)
	if(t_h.Hwrite)
			vif.AHB_DRV_CB.HWdata <= t_h.Hwdata;
		else 
			vif.AHB_DRV_CB.HWdata <= 0;
	//repeat(2)
	//@(vif.AHB_DRV_CB);
	ahb_cfg.drv_data_count++;
	`uvm_info("AHB_DRIVER",$sformatf("printing from driver \n %s", t_h.sprint()),UVM_LOW)
	
$display($time);
endtask


function void ahb_driver::report_phase(uvm_phase phase);
        `uvm_info(get_type_name(), $sformatf("Report: AHB  driver sent %0d transactions", ahb_cfg.drv_data_count),UVM_LOW)
endfunction

