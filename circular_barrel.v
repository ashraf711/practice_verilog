// 8-bit circular-right barrel shifter with tri-state enable

module barrel_shifter_8 (
    input  wire [7:0] a,   
    input  wire [2:0] s,   
    input  wire en, 
    output reg  [7:0] c   
);
    always @* begin
        if (en) begin
            c = 8'bz;                       
        end else begin
            // Circular RIGHT shift by s:
            // Concatenate a with itself (16 bits), right-shift by s, take low 8 bits.
            c = ({a, a} >> s);              
            
        end
    end
endmodule
