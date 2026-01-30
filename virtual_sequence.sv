class virtual_sequence extends uvm_sequence #(uvm_sequence_item);

        `uvm_object_utils(virtual_sequence)

        ahb_sequencer ahb_seqrh[];
        apb_sequencer apb_seqrh[];

        virtual_sequencer vseqrh;

        ahb_apb_env_config e_cfg;

        extern function new(string name = "virtual_sequence");
        extern task body();

endclass

function virtual_sequence::new(string name = "virtual_sequence");
        super.new(name);
endfunction

task virtual_sequence::body();
	if(!uvm_config_db #(ahb_apb_env_config)::get(null,get_full_name(),"ahb_apb_env_config",e_cfg))
		`uvm_fatal("CONFIG","Cannot get() e_cfg from uvm_config_db. Have you set it?")
		ahb_seqrh = new [e_cfg.no_of_ahb_agents];
		apb_seqrh = new [e_cfg.no_of_apb_agents];
		assert($cast(vseqrh, m_sequencer))
	else 
		`uvm_error("body", "error in casting in virtual_sequence")
	foreach(ahb_seqrh[i])
		ahb_seqrh[i] = vseqrh.ahb_seqrh[i];
	foreach(apb_seqrh[i])
		apb_seqrh[i] = vseqrh.apb_seqrh[i];
endtask

class single_seq extends virtual_sequence;

	`uvm_object_utils(single_seq)
	single_transfer c;
	extern function new(string name = "single_seq");
    extern task body();
endclass

function single_seq::new(string name = "single_seq");
        super.new(name);
endfunction

task single_seq::body();
	super.body();
	if(e_cfg.has_ahb_agent)
	begin 
		c = single_transfer::type_id::create("single_transfer_seq");
		c.start(ahb_seqrh[0]);
	end
endtask

class unspecified_seq extends virtual_sequence;

	`uvm_object_utils(unspecified_seq)
	unspecified_length c1;
	extern function new(string name = "unspecified_seq");
        extern task body();
endclass

function unspecified_seq::new(string name = "unspecified_seq");
        super.new(name);
endfunction

task unspecified_seq::body();
	super.body();
	if(e_cfg.has_ahb_agent)
	begin 
		c1 = unspecified_length::type_id::create("unspecified_length_seq");
		c1.start(ahb_seqrh[0]);
	end
endtask

class increment_seq extends virtual_sequence;

	`uvm_object_utils(increment_seq)
	increment c2;
	extern function new(string name = "increment_seq");
    extern task body();
endclass

function increment_seq::new(string name = "increment_seq");
        super.new(name);
endfunction

task increment_seq::body();
	super.body();
	if(e_cfg.has_ahb_agent)
	begin 
		c2 = increment::type_id::create("increment_seq");
		c2.start(ahb_seqrh[0]);
	end
endtask

class wrapping_seq extends virtual_sequence;

	`uvm_object_utils(wrapping_seq)
	wrapping c3;
	extern function new(string name = "wrapping_seq");
    extern task body();
endclass

function wrapping_seq::new(string name = "wrapping_seq");
        super.new(name);
endfunction

task wrapping_seq::body();
	super.body();
	if(e_cfg.has_ahb_agent)
	begin 
		c3 = wrapping::type_id::create("increment");
		c3.start(ahb_seqrh[0]);
	end
endtask



