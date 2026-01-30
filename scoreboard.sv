class scoreboard extends uvm_scoreboard;
	
	//factory registration
	`uvm_component_utils(scoreboard)
	
	//Analysis FIFOs declaration
	uvm_tlm_analysis_fifo #(ahb_trans) fifo_ahb[];
	uvm_tlm_analysis_fifo #(apb_trans) fifo_apb[];
	
	//declare the handles for ahb_xtns and apb_xtns
	ahb_trans ahb_data;
	apb_trans apb_data;
	
	//handles for read and write coverage data
	ahb_trans ahb_cov_data;
	apb_trans apb_cov_data;

	//environment configuration object(handle) declaration:
	ahb_apb_env_config e_cfg;
	ahb_trans q[$];
	int data_verified_count;
	
	extern function new (string name = "scoreboard", uvm_component parent);
	extern function void build_phase (uvm_phase phase);
	extern task run_phase(uvm_phase phase);
	extern function void check_data(apb_trans apb_data);
	extern function void compare(int Hdata, Pdata, Haddr, Paddr);
	extern function void report_phase(uvm_phase phase);
endclass

function scoreboard::new (string name = "scoreboard", uvm_component parent);
	super.new (name, parent);
	//ahb_cov_data = new();
	//apb_cov_data = new();
	//ahb_cg = new();
        //apb_cg = new();
endfunction

function void  scoreboard::build_phase(uvm_phase phase);
	super.build_phase(phase);
	
	//get the config object e_cfg
	if(!uvm_config_db #(ahb_apb_env_config)::get(this, "", "ahb_apb_env_config", e_cfg))
		`uvm_fatal("CONFIG", "Cannot get() e_cfg, have you set() it?")
		
	//create object for analysis fifo
	fifo_ahb = new[e_cfg.no_of_ahb_agents];
	fifo_apb = new[e_cfg.no_of_apb_agents];
	
	foreach(fifo_ahb[i])
	begin
		fifo_ahb[i] = new($sformatf("fifo_ahb[%0d]",i), this);
	end
	
	foreach(fifo_apb[i])
	begin
		fifo_apb[i] = new($sformatf("fifo_apb[%0d]",i), this);
	end
	
endfunction

task scoreboard::run_phase(uvm_phase phase);
fork
  begin
   forever
     begin
   fifo_ahb[0].get(ahb_data);
   q.push_back(ahb_data);
   $display("size of a queue = %0d",q.size);
   //m_cov_data = m_h;
   //m_cov_data.sample();
   end
  end
  
  begin
   forever
     begin
   fifo_apb[0].get(apb_data);
/*   q.push_back(m_h);
   $display("size of a queue = %0d",q.size);*/
   check_data(apb_data);
   //s_cov_data = s_h;
   //m_cov_data.sample();
   end
  end
 join
 
 endtask
 
 function void scoreboard::check_data(apb_trans apb_data);
 ahb_data = q.pop_front();
if(ahb_data.Hwrite)
    begin
    case(ahb_data.Hsize)
     2'b00:
           begin
       if(ahb_data.Haddr[1:0]==2'b00)
        compare(ahb_data.Hwdata[7:0],apb_data.Pwdata[7:0],ahb_data.Haddr,apb_data.Paddr);
       if(ahb_data.Haddr[1:0]==2'b01)
        compare(ahb_data.Hwdata[15:8],apb_data.Pwdata[7:0],ahb_data.Haddr,apb_data.Paddr);
       if(ahb_data.Haddr[1:0]==2'b10)
        compare(ahb_data.Hwdata[23:16],apb_data.Pwdata[7:0],ahb_data.Haddr,apb_data.Paddr);
       if(ahb_data.Haddr[1:0]==2'b11)
        compare(ahb_data.Hwdata[31:24],apb_data.Pwdata[7:0],ahb_data.Haddr,apb_data.Paddr);
       end
     2'b01:
           begin
       if(ahb_data.Haddr[1:0]==2'b00)
        compare(ahb_data.Hwdata[15:0],apb_data.Pwdata[15:0],ahb_data.Haddr,apb_data.Paddr);
       if(ahb_data.Haddr[1:0]==2'b10)
        compare(ahb_data.Hwdata[31:16],apb_data.Pwdata[15:0],ahb_data.Haddr,apb_data.Paddr);
       
       end
     2'b10:
           begin
       
        compare(ahb_data.Hwdata,apb_data.Pwdata,ahb_data.Haddr,apb_data.Paddr);
       
       end
   endcase
  end
else
 begin
    case(ahb_data.Hsize)
     2'b00:
           begin
       if(ahb_data.Haddr[1:0]==2'b00)
        compare(ahb_data.Hrdata[7:0],apb_data.Prdata[7:0],ahb_data.Haddr,apb_data.Paddr);
       if(ahb_data.Haddr[1:0]==2'b01)
        compare(ahb_data.Hrdata[7:0],apb_data.Prdata[15:8],ahb_data.Haddr,apb_data.Paddr);
       if(ahb_data.Haddr[1:0]==2'b10)
        compare(ahb_data.Hrdata[7:0],apb_data.Prdata[23:16],ahb_data.Haddr,apb_data.Paddr);
       if(ahb_data.Haddr[1:0]==2'b11)
        compare(ahb_data.Hrdata[7:0],apb_data.Prdata[31:24],ahb_data.Haddr,apb_data.Paddr);
       end
     2'b01:
           begin
       if(ahb_data.Haddr[1:0]==2'b00)
        compare(ahb_data.Hrdata[15:0],apb_data.Prdata[15:0],ahb_data.Haddr,apb_data.Paddr);
       if(ahb_data.Haddr[1:0]==2'b10)
        compare(ahb_data.Hrdata[15:0],apb_data.Prdata[31:16],ahb_data.Haddr,apb_data.Paddr);
       
       end
     2'b10:
        begin
		compare(ahb_data.Hrdata,apb_data.Prdata,ahb_data.Haddr,apb_data.Paddr);
		end
   endcase
  end
endfunction

function void scoreboard::compare(int Hdata, Pdata, Haddr, Paddr);
if(Haddr == Paddr)
 begin
  $display("ADDRESS COMPARED SUCESSFULLY");
  $display("HAADR=%0h\tPADDR=%0h",Haddr,Paddr);
 end
 else
 begin
  $display("ADDRESS MISMATCH");
  $display("HAADR=%0h\tPADDR=%0h",Haddr,Paddr);
 end
 if(Hdata == Pdata)
 begin
  $display("DATA COMPARED SUCESSFULLY");
  $display("HDATA=%0h\tPDATA=%0h",Hdata,Pdata);
 end
 else
 begin
  $display("DATA MISMATCH");
  $display("HDATA=%0h\tPDATA=%0h",Hdata,Pdata);
 end
 
 data_verified_count++;

endfunction


function void scoreboard::report_phase(uvm_phase phase);
 `uvm_info(get_type_name(), $sformatf("Report: Number of DATA VERIFIED ---> %0d", data_verified_count), UVM_LOW) 
endfunction



