interface apb_if( input bit clk);
	
	bit PEnable;
	bit PWrite;
	bit [31:0] PWdata;
	bit [31:0] PAddr;
	bit [3:0] Pselx;
	bit [31:0] Prdata;
	
	clocking APB_DRV_CB @(posedge clk);
		default input #1 output #1;
			input PEnable;
			input PWrite;
			output Prdata;
			input PAddr;
			input Pselx;
			
	endclocking
	
	clocking APB_MON_CB @(posedge clk);
		default input #1 output #1;
			input PEnable;
			input PWrite;
			input PWdata;
			input Prdata;
			input PAddr;
			input Pselx;
	endclocking
	
	modport APB_DRV_MP(clocking APB_DRV_CB);
	modport APB_MON_MP(clocking APB_MON_CB);
endinterface



