class ahb_sequence extends uvm_sequence #(ahb_trans);

        `uvm_object_utils(ahb_sequence)
             
        extern function new(string name = "ahb_sequence");
endclass

function ahb_sequence::new(string name = "ahb_sequence");
        super.new(name);
endfunction

class single_transfer extends ahb_sequence;
	`uvm_object_utils(single_transfer)
	
	extern function new(string name = "single_transfer");
	extern task body();
endclass

function single_transfer::new(string name = "single_transfer");
        super.new(name);
endfunction

task single_transfer::body();

	bit [31:0] haddr;
        bit hwrite;
        bit [2:0] hsize;
        bit [2:0] hburst;
		begin
			req = ahb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize() with {Htrans == 2'b10 ; Hwrite ==1'b1; Hburst == 3'b000;});
			finish_item(req);

			haddr = req.Haddr;
			 hwrite = req.Hwrite;
			hsize = req.Hsize;
			hburst = req.Hburst;
		end

endtask

class unspecified_length extends ahb_sequence;

	`uvm_object_utils(unspecified_length)

	extern function new(string name = "unspecified_length");
	extern task body();
endclass

function unspecified_length::new(string name = "unspecified_length");
        super.new(name);
endfunction

task unspecified_length::body();

		bit [31:0] haddr;
        bit hwrite;
        bit [2:0] hsize;
        bit [2:0] hburst;

	begin
		req = ahb_trans::type_id::create("req");
		start_item(req);
		assert(req.randomize() with {req.Htrans == 2'b10 ; req.Hwrite ==1'b1; req.Hburst == 3'b001;});
		finish_item(req);
 		$display("----------------------------------------%d------------------------------------------",req.length);
		haddr = req.Haddr;
		hwrite = req.Hwrite;
		hsize = req.Hsize;
		hburst = req.Hburst;

	/*if(req.Hburst == 3'b000) //single transfer
		begin
			start_item(req);
                	assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b10 ; Hwdata inside {[0:32'h0000_ffff]};});
			haddr = req.Haddr;
                	finish_item(req); 
		end
	else if(req.Hburst == 3'b001) // for unspecified length
		begin*/
		if(req.Hsize == 3'b000)
		begin
		for(int i = 0; i<(req.length-1); i++)
		begin
		start_item(req);
                        assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 1'b1;});
						haddr = req.Haddr;
                        finish_item(req);	 
		end
		end

	 if(req.Hsize == 3'b001)
                begin
                for(int i = 0; i<(req.length-1); i++)
                begin
                start_item(req);
                assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 2'b10;});
                        haddr = req.Haddr;
                        finish_item(req);
                end
                end
	 if(req.Hsize == 3'b010)
                begin
                for(int i = 0; i<(req.length-1); i++)
                begin
                start_item(req);
                assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 3'b100;});
                        haddr = req.Haddr;
                        finish_item(req);
                end
                end
	end
	//end
	/*start_item(req);
	assert(req.randomize() with {Htrans == 2'b00 ;})
	finish_item(req);*/
endtask


class increment extends ahb_sequence;

	`uvm_object_utils(increment)

	extern function new(string name = "increment");
        extern task body();
endclass

function increment::new(string name = "increment");
        super.new(name);
endfunction

task increment::body();

		bit [31:0] haddr;
        bit hwrite;
        bit [2:0] hsize;
        bit [2:0] hburst;

	//req = ahb_trans::type_id::create("req");
	begin
		req = ahb_trans::type_id::create("req");
		start_item(req);
		assert(req.randomize() with {req.Htrans == 2'b10 ; Hwrite == 1'b1;req.Hburst inside {3,5,7};});
		finish_item(req);

	haddr = req.Haddr;
	hwrite = req.Hwrite;
	hsize = req.Hsize;
	hburst = req.Hburst;

	if(req.Hburst == 3'b011) // for increment 4
		begin
		for(int i = 0; i<3; i++)
		begin
		start_item(req);
		if(req.Hsize == 3'b000)
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 4'b0001;});
			
		if(req.Hsize == 3'b001)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 4'b0010;});
                        
        if(req.Hsize == 3'b010)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 4'b0100;});
                        
                        finish_item(req);
						haddr = req.Haddr;
        end
        end
	
	
	if(req.Hburst == 3'b101) // for increment 8
		begin
		for(int i = 0; i<7; i++)
		begin
		start_item(req);
		if(req.Hsize == 3'b000)
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 4'b0001;});
			
		if(req.Hsize == 3'b001)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 4'b0010;});
                        
        if(req.Hsize == 3'b010)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 4'b0100;});
                        
                        finish_item(req);
						haddr = req.Haddr;
        end
        end
		
	if(req.Hburst == 3'b111) // for increment 16
		begin
		for(int i = 0; i<15; i++)
		begin
		start_item(req);
		if(req.Hsize == 3'b000)
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 4'b0001;});
			
		if(req.Hsize == 3'b001)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 4'b0010;});
                        
        if(req.Hsize == 3'b010)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == haddr+ 4'b0100;});
                        
                        finish_item(req);
						haddr = req.Haddr;
        end
        end
		
		/*start_item(req);
		assert(req.randomize() with {Htrans == 2'b00;});
		finish_item(req);*/
	
	end
endtask


class wrapping extends ahb_sequence;

	`uvm_object_utils(wrapping)

	extern function new(string name = "wrapping");
        extern task body();
endclass

function wrapping::new(string name = "wrapping");
        super.new(name);
endfunction

task wrapping::body();

		bit [31:0] haddr;
        bit hwrite;
        bit [2:0] hsize;
        bit [2:0] hburst;

	//req = ahb_trans::type_id::create("req");
	begin
		req = ahb_trans::type_id::create("req");
		start_item(req);
		assert(req.randomize() with {req.Htrans == 2'b10 ; Hwrite == 1'b1; req.Hburst inside {2,4,6};});
		finish_item(req);

	haddr = req.Haddr;
	hwrite = req.Hwrite;
	hsize = req.Hsize;
	hburst = req.Hburst;

	if(req.Hburst == 3'b010) // for wrapping 4
		begin
		for(int i = 0; i<3; i++)
		begin
		start_item(req);
		if(req.Hsize == 3'b000)
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == {haddr[31:2],haddr[1:0]+ 1'b1};});
			
		if(req.Hsize == 3'b001)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == {haddr[31:3],haddr[2:0]+ 2'b10};});
                        
        if(req.Hsize == 3'b010)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == {haddr[31:4],haddr[3:0]+ 3'b100};});
                        
                        finish_item(req);
						haddr = req.Haddr;
        end
        end
	
	
	if(req.Hburst == 3'b100) // for wrapping 8
		begin
		for(int i = 0; i<7; i++)
		begin
		start_item(req);
		if(req.Hsize == 3'b000)
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == {haddr[31:3],haddr[2:0]+ 1'b1};});
			
		if(req.Hsize == 3'b001)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == {haddr[31:4],haddr[3:0]+ 2'b10};});
                        
        if(req.Hsize == 3'b010)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == {haddr[31:5],haddr[4:0]+ 3'b100};});
                        
                        finish_item(req);
						haddr = req.Haddr;
        end
        end
		
	if(req.Hburst == 3'b011) // for wrapping 16
		begin
		for(int i = 0; i<15; i++)
		begin
		start_item(req);
		if(req.Hsize == 3'b000)
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == {haddr[31:4],haddr[3:0]+ 1'b1};});
			
		if(req.Hsize == 3'b001)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == {haddr[31:5],haddr[4:0]+ 2'b10};});
                        
        if(req.Hsize == 3'b010)
                
            assert(req.randomize() with { Hsize == hsize; Hburst == hburst; Hwrite == hwrite;  Htrans == 2'b11 ; Haddr == {haddr[31:6],haddr[5:0]+ 3'b100};});
                        
                        finish_item(req);
						haddr = req.Haddr;
        end
        end
		
		/*start_item(req);
		assert(req.randomize() with {Htrans == 2'b00 ;});
		finish_item(req);*/
	
	end
endtask



