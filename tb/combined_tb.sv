`timescale 1ns/1ps

module spi_system_tb;


// System signals
logic clk;
logic rst;
logic start;


// Data to send
logic [7:0] master_tx;
logic [7:0] slave_tx;


// SPI wires
logic mosi;
logic miso;
logic sclk;
logic ss;


// Results
logic [7:0] master_rx;
logic master_busy;

logic [7:0] slave_rx;
logic slave_done;


/////////////////////////////////////////////////
// Clock generation (50 MHz)
/////////////////////////////////////////////////

always #10 clk = ~clk;


/////////////////////////////////////////////////
// Master
/////////////////////////////////////////////////

spi_master master(
    .clk(clk),
    .rst(rst),
    .start(start),

    .data_in(master_tx),
    .miso(miso),

    .mosi(mosi),
    .sclk(sclk),
    .ss(ss),

    .data_out(master_rx),
    .busy(master_busy)
);


/////////////////////////////////////////////////
// Slave
/////////////////////////////////////////////////

spi_slave slave(
    .sclk(sclk),
    .ss(ss),
    .rst(rst),

    .mosi(mosi),
    .data_in(slave_tx),

    .miso(miso),
    .data_out(slave_rx),
    .done(slave_done)
);


/////////////////////////////////////////////////
// Test sequence
/////////////////////////////////////////////////

initial begin

    // Initialize
    clk = 0;
    rst = 1;
    start = 0;

    master_tx = 8'h00;
    slave_tx  = 8'h00;


    // Reset
    #100;
    rst = 0;


    // Load data
    master_tx = 8'hB2;
    slave_tx  = 8'h5A;


    // Start transfer
    @(posedge clk);
    start = 1;

    @(posedge clk);
    start = 0;


    // Wait until master starts
    wait(master_busy == 1);


    // Wait until transfer finishes
    wait(master_busy == 0);


    #50;


    /////////////////////////////////////////////
    // Check results
    /////////////////////////////////////////////

    if(master_rx == 8'h5A)
        $display("MASTER PASS: Received %h", master_rx);
    else
        $display("MASTER FAIL: Received %h", master_rx);


    if(slave_rx == 8'hB2)
        $display("SLAVE PASS: Received %h", slave_rx);
    else
        $display("SLAVE FAIL: Received %h", slave_rx);


    $finish;

end


endmodule