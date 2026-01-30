class apb_trans extends uvm_sequence_item;

        `uvm_object_utils(apb_trans)

        bit Penable, Pwrite; 

        //APB read data bus - slave
        rand bit [31:0] Prdata;

        //APB write data bus - master
        bit [31:0] Pwdata;

        //APB addr bus - master
        bit [31:0] Paddr;

        //APB select - master
        bit [3:0] Pselx;

	
	extern function new(string name = "apb_trans");
        extern function void do_print(uvm_printer printer);
endclass

function apb_trans::new(string name = "apb_trans");
        super.new(name);
endfunction

function void apb_trans::do_print(uvm_printer printer);

        super.do_print(printer);
        printer.print_field("Paddr", this.Paddr, 32, UVM_HEX);
        printer.print_field("Penable", this.Penable, 1, UVM_DEC);
        printer.print_field("Pwrite", this.Pwrite, 1, UVM_DEC);
        printer.print_field("Pselx", this.Pselx, 4, UVM_DEC);
        printer.print_field("Prdata", this.Prdata, 32, UVM_HEX);
	printer.print_field("Pwdata", this.Pwdata, 32, UVM_HEX);

endfunction




