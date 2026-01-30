class ahb_apb_test extends uvm_test;

	`uvm_component_utils(ahb_apb_test)

	ahb_apb_env_config e_cfg;
	ahb_apb_env env;

	ahb_agent_config ahb_cfg[];
	apb_agent_config apb_cfg[];

	bit has_ahb_agent = 1;
    bit has_apb_agent = 1;

	int no_of_ahb_agents=1;
	int no_of_apb_agents=1;
	bit has_scoreboard=1;
//	bit has_virtual_sequencer=1;

	extern function new(string name="TEST",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern function void ahb_apb_config();
	extern function void end_of_eloboration_phase(uvm_phase phase);

endclass

function ahb_apb_test:: new(string name="TEST",uvm_component parent);
	super.new(name,parent);
endfunction

function void ahb_apb_test:: build_phase(uvm_phase phase);
	super.build_phase(phase);	

	e_cfg = ahb_apb_env_config::type_id::create("ahb_apb_env_config", this);
        //env   = ahb_apb_env::type_id::create("ahb_apb_env", this);
	if(has_ahb_agent)
	begin
		e_cfg.ahb_cfg=new[no_of_ahb_agents];
	end
	
	if(has_apb_agent)
	begin
		e_cfg.apb_cfg=new[no_of_apb_agents];
	end
	ahb_apb_config();
	
	uvm_config_db#(ahb_apb_env_config) ::set(this,"*","ahb_apb_env_config",e_cfg);
	env   = ahb_apb_env::type_id::create("ahb_apb_env", this);
	$display("env");
endfunction

function void ahb_apb_test::ahb_apb_config();

	if(has_apb_agent)
	begin
		//ahb_cfg=new[no_of_ahb_agents];
        apb_cfg=new[no_of_apb_agents];

        foreach(apb_cfg[i])
        begin
                apb_cfg[i]=apb_agent_config::type_id::create($sformatf("apb_cfg[%0d]",i));
                if(!uvm_config_db #(virtual apb_if)::get(this,"","apb_vif",apb_cfg[i].vif))
                        `uvm_fatal("TEST","cannot get config data");

                apb_cfg[i].is_active=UVM_ACTIVE;
                e_cfg.apb_cfg[i]=apb_cfg[i];
        end
	end
	if(has_ahb_agent)
	begin
	ahb_cfg=new[no_of_ahb_agents];	
        foreach(ahb_cfg[i])
        begin
                ahb_cfg[i]=ahb_agent_config::type_id::create($sformatf("ahb_cfg[%0d]",i));
                if(!uvm_config_db #(virtual ahb_if)::get(this,"","ahb_vif",ahb_cfg[i].vif))
                        `uvm_fatal("TEST","cannot get config data");

                ahb_cfg[i].is_active=UVM_ACTIVE;
                e_cfg.ahb_cfg[i]=ahb_cfg[i];
	end
        end
	e_cfg.has_ahb_agent = has_ahb_agent;
	e_cfg.has_apb_agent = has_apb_agent;
        e_cfg.no_of_ahb_agents=no_of_ahb_agents;
        e_cfg.no_of_apb_agents=no_of_apb_agents;
        e_cfg.has_scoreboard=has_scoreboard;

endfunction

function void ahb_apb_test::end_of_eloboration_phase(uvm_phase phase);
	uvm_top.print_topology();
endfunction

class single_test extends ahb_apb_test;

	`uvm_component_utils(single_test)
	
	single_seq c;
	
	extern function new(string name="single_test",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
endclass

function single_test:: new(string name="single_test",uvm_component parent);
	super.new(name,parent);
endfunction

function void single_test::build_phase(uvm_phase phase);
	super.build_phase(phase);
endfunction

task single_test::run_phase(uvm_phase phase);
	phase.raise_objection(this);
	c = single_seq::type_id::create("c");
	c.start(env.vseqrh);
    	#100;
	phase.drop_objection(this);
endtask


class unspecified_test extends ahb_apb_test;

	`uvm_component_utils(unspecified_test)
	
	unspecified_seq c1;
	
	extern function new(string name="unspecified_test",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
endclass

function unspecified_test:: new(string name="unspecified_test",uvm_component parent);
	super.new(name,parent);
endfunction

function void unspecified_test::build_phase(uvm_phase phase);
	super.build_phase(phase);
endfunction

task unspecified_test::run_phase(uvm_phase phase);
	phase.raise_objection(this);
	c1 = unspecified_seq::type_id::create("c1");
	c1.start(env.vseqrh);
    	#100;
	phase.drop_objection(this);
endtask

class increment_test extends ahb_apb_test;

	`uvm_component_utils(increment_test)
	
	increment_seq c2;
	
	extern function new(string name="increment_test",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
endclass

function increment_test:: new(string name="increment_test",uvm_component parent);
	super.new(name,parent);
endfunction

function void increment_test::build_phase(uvm_phase phase);
	super.build_phase(phase);
endfunction

task increment_test::run_phase(uvm_phase phase);
	phase.raise_objection(this);
	c2 = increment_seq::type_id::create("c2");
	c2.start(env.vseqrh);
        #100;
	phase.drop_objection(this);
endtask

class wrapping_test extends ahb_apb_test;

	`uvm_component_utils(wrapping_test)
	
	wrapping_seq c3;
	
	extern function new(string name="wrapping_test",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
endclass

function wrapping_test:: new(string name="wrapping_test",uvm_component parent);
	super.new(name,parent);
endfunction

function void wrapping_test::build_phase(uvm_phase phase);
	super.build_phase(phase);
endfunction

task wrapping_test::run_phase(uvm_phase phase);
	phase.raise_objection(this);
	c3 = wrapping_seq::type_id::create("c3");
	c3.start(env.vseqrh);
        #100;
	phase.drop_objection(this);
endtask



