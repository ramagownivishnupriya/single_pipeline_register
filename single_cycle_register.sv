module single_register#(
    parameter ,data_width = 8
)(
    input  logic                     clk,
    input  logic                     rst,

    // Input interface
    input  logic [data_width-1:0]     datain,
    input  logic                     validin,
    output logic                     readyin,

    // Output interface
    output logic [data_width-1:0]     dataout,
    output logic                     validout,
    input  logic                     readyout
);

    logic [data_width-1:0] datareg;
    logic                  validreg;

    logic insent;
    logic outsent;

    // Handshake logic
    assign readyin  = ~validreg || (validout && readyout);
    assign insent   = validin  && readyin;
    assign outsent  = validout && readyout;

    // output assignment
    assign dataout  = datareg;
    assign validout = validreg;

    // Storage element
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            datareg  <= '0;
            validreg <= 1'b0;
        end
        else begin
            case ({insent, outsent})
                2'b10: begin // input only
                    datareg  <= datain;
                    validreg <= 1'b1;
                end
                2'b01: begin // output only
                    validreg <= 1'b0;
                end
                2'b11: begin // simultaneous in & out
                    datareg  <= datain;
                    validreg <= 1'b1;
                end
                default: ;   // idle
            endcase
        end
    end

endmodule

