class apb_driver extends uvm_driver #(apb_trans);

	//factory registration
	`uvm_component_utils(apb_driver)

	virtual apb_if.APB_DRV_MP vif;

//	apb_trans xtn;

	apb_agent_config apb_cfg;

	extern function new(string name="APB_DRIVER",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern function void connect_phase(uvm_phase phase);
	extern task run_phase(uvm_phase);
	extern task drive(apb_trans t_h);	
	extern function void report_phase(uvm_phase phase);

endclass

//---------Constructor-----------//
function apb_driver::new(string name="APB_DRIVER",uvm_component parent);
	super.new(name,parent);
endfunction

//----------Build Phase---------//
function void apb_driver::build_phase(uvm_phase phase);
	super.build_phase(phase);

	if(!uvm_config_db #(apb_agent_config)::get(this,"","apb_agent_config",apb_cfg))
		`uvm_fatal("DRIVER","cannot get config data");

endfunction

//---------------Connect Phase-------------//
function void apb_driver::connect_phase(uvm_phase phase);

	vif=apb_cfg.vif;
endfunction

task apb_driver::run_phase(uvm_phase phase);

req = apb_trans::type_id::create("req");
forever 
	begin
		drive(req);
	end

endtask

task apb_driver::drive(apb_trans t_h);

	wait(vif.APB_DRV_CB.Pselx != 0)
	if(vif.APB_DRV_CB.PWrite == 0)
	vif.APB_DRV_CB.Prdata <= {$random};
	repeat(2) 
	@(vif.APB_DRV_CB);
	apb_cfg.drv_data_count++;
	`uvm_info("APB_DRIVER",$sformatf("printing from driver \n %s", t_h.sprint()),UVM_LOW)
endtask

function void apb_driver::report_phase(uvm_phase phase);
        `uvm_info(get_type_name(), $sformatf("Report: APB  driver sent %0d transactions", apb_cfg.drv_data_count),UVM_LOW)
endfunction





