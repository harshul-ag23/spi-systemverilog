module spi_slave(
    input sclk,
    input ss,
    input rst,
    
    input mosi,
    input [7:0] data_in,

    output logic miso,
    output logic [7:0] data_out,
    output logic done
);

logic [7:0] tx_shift;
logic [7:0] rx_shift;
logic [2:0] bit_count;


//////////////////////////////////////////////////
// Start of transaction
// SS goes low
//////////////////////////////////////////////////
always @(negedge ss or posedge rst)
begin
    if(rst)
    begin
        tx_shift  <= 0;
        rx_shift  <= 0;
        bit_count <= 0;
        miso      <= 0;
        done      <= 0;
    end
    else
    begin
        // Load data to transmit
        tx_shift <= data_in;

        // Put first bit before first SCLK
        miso <= data_in[7];

        // Prepare for receiving
        rx_shift <= 0;
        bit_count <= 0;
        done <= 0;
    end
end


//////////////////////////////////////////////////
// Receive MOSI on rising SCLK
//////////////////////////////////////////////////
always @(posedge sclk or posedge rst)
begin
    if(rst)
    begin
        rx_shift <= 0;
        bit_count <= 0;
        data_out <= 0;
        done <= 0;
    end

    else if(!ss)
    begin
        rx_shift <= {rx_shift[6:0], mosi};

        if(bit_count < 7)
        begin
            bit_count <= bit_count + 1;
        end
        else
        begin
            $display("Slave received last bit at time %0t", $time);
            data_out <= {rx_shift[6:0], mosi};
            done <= 1;
        end
    end
end


//////////////////////////////////////////////////
// Send next MISO bit on falling SCLK
//////////////////////////////////////////////////
always @(negedge sclk or posedge rst)
begin
    if(rst)
    begin
        tx_shift <= 0;
        miso <= 0;
    end

    else if(!ss)
    begin
        tx_shift <= tx_shift << 1;

        // Uses old value because of <=
        miso <= tx_shift[6];
    end
end

endmodule