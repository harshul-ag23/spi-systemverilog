module spi_master(
    input clk,
    input rst,
    input start,

    input [7:0] data_in,
    input miso,

    output logic mosi,
    output logic sclk,
    output logic ss,

    output logic [7:0] data_out,
    output logic busy
);

parameter CLK_DIV = 4;

// Internal registers
logic [7:0] tx_shift;
logic [7:0] rx_shift;

logic [2:0] bit_count;
logic [2:0] clk_count;



typedef enum logic{
IDLE,
TRANSFER}state_t;

state_t state;


always_ff @(posedge clk or posedge rst)
begin

    if(rst)
    begin
        mosi <= 0;
        sclk <= 0;
        ss <= 1;
        busy <= 0;

        tx_shift <= 0;
        rx_shift <= 0;

        bit_count <= 0;
        clk_count <= 0;

        data_out <= 0;

        state <= IDLE;
    end


    else
    begin

        case(state)

        //-------------------------------------------------
        IDLE:
        //-------------------------------------------------
        begin

            sclk <= 0;
            ss <= 1;
            busy <= 0;

            clk_count <= 0;
            bit_count <= 0;


            if(start)
            begin

                // Load data to transmit
                tx_shift <= data_in;


                // Put first bit on MOSI before first clock
                mosi <= data_in[7];


                ss <= 0;
                busy <= 1;

                state <= TRANSFER;

            end

        end


        //-------------------------------------------------
        TRANSFER:
        //-------------------------------------------------
        begin

            // Clock divider
            if(clk_count < CLK_DIV-1)
            begin

                clk_count <= clk_count + 1;

            end


            else
            begin

                clk_count <= 0;


                // Toggle SPI clock
                sclk <= ~sclk;


                //------------------------------------------------
                // Rising edge: receive data
                //------------------------------------------------

                if(sclk == 0)
                begin

                    rx_shift <= {
                        rx_shift[6:0],
                        miso
                    };


                    if(bit_count < 7)
                    begin
                        bit_count <= bit_count + 1;
                    end


                    else
                    begin

                        data_out <= {
                            rx_shift[6:0],
                            miso
                        };

                        busy <= 0;
                     //   ss <= 1;
                      //  sclk <= 0;

                        state <= IDLE;

                    end

                end


                //------------------------------------------------
                // Falling edge: send next bit
                //------------------------------------------------

                else
                begin

                    tx_shift <= tx_shift << 1;


                    mosi <= tx_shift[6];

                end

            end

        end


        endcase

    end

end


endmodule