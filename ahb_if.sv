interface ahb_if( input bit clk);
	
	bit HResetn;
	bit [1:0]HTrans;
	bit HWrite;
	bit HSelAPBif;
	bit HReadyin;
	bit HReadyout;
	bit [1:0] HResp;
	bit [31:0] HWdata;
	bit [31:0] HAddr;
	bit [2:0] Hsize;
	bit [2:0] Hburst;
	bit [31:0] Hrdata;
	
	clocking AHB_DRV_CB @(posedge clk);
		default input #1 output #1;
			output HResetn;
			output HTrans;
			output HWrite;
			output HSelAPBif;
			output HReadyin;
			input HReadyout;
			output Hburst;
			output Hsize;
			output HWdata;
			output HAddr;
	endclocking
	
	clocking AHB_MON_CB @(posedge clk);
		default input #1 output #1;
			input HResetn;
			input HTrans;
			input HWrite;
			input HSelAPBif;
			input HReadyin;
			input Hsize;
			input Hburst;
			input HWdata;
			input Hrdata;
			input HAddr;
			input HReadyout;
	endclocking
	
	modport AHB_DRV_MP(clocking AHB_DRV_CB);
	modport AHB_MON_MP(clocking AHB_MON_CB);
endinterface



