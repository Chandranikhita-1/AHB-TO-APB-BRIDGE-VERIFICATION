module top;

        //Import packages:
        import ahb_apb_pkg::*;
        import uvm_pkg::*;

        //Generate clock signal:
        bit clock;

        initial
                begin
                        clock = 1'b0;
                        forever #10 clock = ~clock;
                end

        //interface instantiation
          ahb_if in0(clock);
          apb_if in1(clock);

        rtl_top DUT(
            .Hclk(clock),
            .Hresetn(in0.HResetn),
            .Htrans(in0.HTrans),
            .Hsize(in0.Hsize),
            .Hreadyin(in0.HReadyin),
            .Hwdata(in0.HWdata),
            .Haddr(in0.HAddr),
            .Hwrite(in0.HWrite),
            .Hrdata(in0.Hrdata),
            .Hresp(in0.HResp),
            .Hreadyout(in0.HReadyout),
            .Pselx(in1.Pselx),
            .Pwrite(in1.PWrite),
            .Penable(in1.PEnable),
	    .Prdata(in1.Prdata),
            .Paddr(in1.PAddr),
	    .Pwdata(in1.PWdata)
            ) ;

                initial
                        begin
                                uvm_config_db #(virtual ahb_if)::set(null, "*", "ahb_vif", in0);
                                uvm_config_db #(virtual apb_if)::set(null, "*", "apb_vif", in1);


                                run_test();
                        end
endmodule





