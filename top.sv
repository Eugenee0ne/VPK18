module top #(
    parameter FIFO_DEPTH = 256
)(
    input  wire clk,
    input  wire rst,

    // Разрешение записи новых данных в регистры
    input  wire reg_en,

    // Входной 8-битный поток
    input  wire signed [7:0] data_in,

    // Управление FIFO1
    input  wire fifo1_wren,
    input  wire fifo1_rden,

    // Управление FIFO2
    input  wire fifo2_wren,
    input  wire fifo2_rden,

    // Девять 8-битных коэффициентов
    input  wire signed [7:0] coeff0,
    input  wire signed [7:0] coeff1,
    input  wire signed [7:0] coeff2,
    input  wire signed [7:0] coeff3,
    input  wire signed [7:0] coeff4,
    input  wire signed [7:0] coeff5,
    input  wire signed [7:0] coeff6,
    input  wire signed [7:0] coeff7,
    input  wire signed [7:0] coeff8,

    // Флаги FIFO1
    output wire fifo1_full,
    output wire fifo1_empty,

    // Флаги FIFO2
    output wire fifo2_full,
    output wire fifo2_empty,

    // Итоговый результат
    output wire signed [19:0] result,
    output wire [7:0] pixel_out
);

    // Выходы FIFO
    wire signed [7:0] fifo1_q;
    wire signed [7:0] fifo2_q;


    // ============================================================
    // FIFO1
    //
    // На вход FIFO1 поступает общий входной поток data_in.
    // ============================================================

    fifo #(
        .DATA_WIDTH (8),
        .DEPTH      (FIFO_DEPTH)
    ) fifo_1 (
        .clk   (clk),
        .rst   (rst),

        .wren  (fifo1_wren),
        .rden  (fifo1_rden),

        .data  (data_in),
        .q     (fifo1_q),

        .full  (fifo1_full),
        .empty (fifo1_empty)
    );


    // ============================================================
    // FIFO2
    //
    // FIFO2 стоит последовательно после FIFO1.
    // На вход data FIFO2 поступает выход q FIFO1.
    // ============================================================

    fifo #(
        .DATA_WIDTH (8),
        .DEPTH      (FIFO_DEPTH)
    ) fifo_2 (
        .clk   (clk),
        .rst   (rst),

        .wren  (fifo2_wren),
        .rden  (fifo2_rden),

        .data  (fifo1_q),
        .q     (fifo2_q),

        .full  (fifo2_full),
        .empty (fifo2_empty)
    );


    // ============================================================
    // Выходы регистров
    // ============================================================

    wire signed [7:0] reg0_q;
    wire signed [7:0] reg1_q;
    wire signed [7:0] reg2_q;

    wire signed [7:0] reg3_q;
    wire signed [7:0] reg4_q;
    wire signed [7:0] reg5_q;

    wire signed [7:0] reg6_q;
    wire signed [7:0] reg7_q;
    wire signed [7:0] reg8_q;


    // ============================================================
    // Первая группа регистров
    //
    // Источник данных: data_in
    // ============================================================

    shift_register reg_0 (
        .clk  (clk),
        .rst  (rst),
        .en   (reg_en),
        .data (data_in),
        .q    (reg0_q)
    );


    shift_register reg_1 (
        .clk  (clk),
        .rst  (rst),
        .en   (reg_en),
        .data (reg0_q),
        .q    (reg1_q)
    );


    shift_register reg_2 (
        .clk  (clk),
        .rst  (rst),
        .en   (reg_en),
        .data (reg1_q),
        .q    (reg2_q)
    );


    // ============================================================
    // Вторая группа регистров
    //
    // Источник данных: выход FIFO1
    // ============================================================

    shift_register reg_3 (
        .clk  (clk),
        .rst  (rst),
        .en   (reg_en),
        .data (fifo1_q),
        .q    (reg3_q)
    );


    shift_register reg_4 (
        .clk  (clk),
        .rst  (rst),
        .en   (reg_en),
        .data (reg3_q),
        .q    (reg4_q)
    );


    shift_register reg_5 (
        .clk  (clk),
        .rst  (rst),
        .en   (reg_en),
        .data (reg4_q),
        .q    (reg5_q)
    );


    // ============================================================
    // Третья группа регистров
    //
    // Источник данных: выход FIFO2
    // ============================================================

    shift_register reg_6 (
        .clk  (clk),
        .rst  (rst),
        .en   (reg_en),
        .data (fifo2_q),
        .q    (reg6_q)
    );


    shift_register reg_7 (
        .clk  (clk),
        .rst  (rst),
        .en   (reg_en),
        .data (reg6_q),
        .q    (reg7_q)
    );


    shift_register reg_8 (
        .clk  (clk),
        .rst  (rst),
        .en   (reg_en),
        .data (reg7_q),
        .q    (reg8_q)
    );


    // ============================================================
    // Выходы умножителей
    //
    // 8 бит × 8 бит = 16 бит
    // ============================================================

    wire signed [15:0] mult0_q;
    wire signed [15:0] mult1_q;
    wire signed [15:0] mult2_q;

    wire signed [15:0] mult3_q;
    wire signed [15:0] mult4_q;
    wire signed [15:0] mult5_q;

    wire signed [15:0] mult6_q;
    wire signed [15:0] mult7_q;
    wire signed [15:0] mult8_q;


    // ============================================================
    // Умножители первой группы
    //
    // Умножители подключены к выходам REG0...REG2.
    // ============================================================

    mult mult_0 (
        .clk   (clk),
        .dataa (reg0_q),
        .datab (coeff0),
        .q     (mult0_q)
    );


    mult mult_1 (
        .clk   (clk),
        .dataa (reg1_q),
        .datab (coeff1),
        .q     (mult1_q)
    );


    mult mult_2 (
        .clk   (clk),
        .dataa (reg2_q),
        .datab (coeff2),
        .q     (mult2_q)
    );


    // ============================================================
    // Умножители второй группы
    //
    // Умножители подключены к выходам REG3...REG5,
    // ============================================================

    mult mult_3 (
        .clk   (clk),
        .dataa (reg3_q),
        .datab (coeff3),
        .q     (mult3_q)
    );


    mult mult_4 (
        .clk   (clk),
        .dataa (reg4_q),
        .datab (coeff4),
        .q     (mult4_q)
    );


    mult mult_5 (
        .clk   (clk),
        .dataa (reg5_q),
        .datab (coeff5),
        .q     (mult5_q)
    );


    // ============================================================
    // Умножители третьей группы
    //
    // Умножители подключены к выходам REG6...REG8,
    // ============================================================

    mult mult_6 (
        .clk   (clk),
        .dataa (reg6_q),
        .datab (coeff6),
        .q     (mult6_q)
    );


    mult mult_7 (
        .clk   (clk),
        .dataa (reg7_q),
        .datab (coeff7),
        .q     (mult7_q)
    );


    mult mult_8 (
        .clk   (clk),
        .dataa (reg8_q),
        .datab (coeff8),
        .q     (mult8_q)
    );


    // ============================================================
    // Дерево сумматоров
    //
    // Каждый ADD зарегистрирован и вносит задержку 1 такт.
    //
    // Уровень 1:
    //   4 * 16 + 16 → 17 бит
    //
    // Уровень 2:
    //   2 * 17 + 17 → 18 бит
    //
    // Уровень 3:
    //   18 + 18 → 19 бит
    //
    // Уровень 4:
    //   19 + 19 → 20 бит
    // ============================================================


    // ============================================================
    // Уровень 1
    // ============================================================

    wire signed [16:0] sum01;
    wire signed [16:0] sum23;
    wire signed [16:0] sum45;
    wire signed [16:0] sum67;


    add #(
        .WIDTH(16)
    ) add_01 (
        .clk   (clk),
        .dataa (mult0_q),
        .datab (mult1_q),
        .q     (sum01)
    );


    add #(
        .WIDTH(16)
    ) add_23 (
        .clk   (clk),
        .dataa (mult2_q),
        .datab (mult3_q),
        .q     (sum23)
    );


    add #(
        .WIDTH(16)
    ) add_45 (
        .clk   (clk),
        .dataa (mult4_q),
        .datab (mult5_q),
        .q     (sum45)
    );


    add #(
        .WIDTH(16)
    ) add_67 (
        .clk   (clk),
        .dataa (mult6_q),
        .datab (mult7_q),
        .q     (sum67)
    );




    // ============================================================
    // Уровень 2
    // ============================================================

    wire signed [17:0] sum03;
    wire signed [17:0] sum47;



    add #(
        .WIDTH(17)
    ) add_03 (
        .clk   (clk),
        .dataa (sum01),
        .datab (sum23),
        .q     (sum03)
    );


    add #(
        .WIDTH(17)
    ) add_47 (
        .clk   (clk),
        .dataa (sum45),
        .datab (sum67),
        .q     (sum47)
    );




    // ============================================================
    // Уровень 3
    // ============================================================

    wire signed [18:0] sum07;


    add #(
        .WIDTH(18)
    ) add_07 (
        .clk   (clk),
        .dataa (sum03),
        .datab (sum47),
        .q     (sum07)
    );


    // Три регистра выравнивают mult8_q с тремя уровнями дерева ADD.
    reg signed [15:0] mult8_d1, mult8_d2, mult8_d3;

    always @(posedge clk) begin
        mult8_d1 <= mult8_q;
        mult8_d2 <= mult8_d1;
        mult8_d3 <= mult8_d2;
    end

    wire signed [18:0] mult8_aligned = {{3{mult8_d3[15]}}, mult8_d3};


    // ============================================================
    // Уровень 4
    //
    // Складываются:
    //   mult0 + mult1 + ... + mult7
    // и
    //   mult8
    //
    // Оба входа синхронизированы по задержке.
    // ============================================================

    add #(
        .WIDTH(19)
    ) add_final (
        .clk   (clk),
        .dataa (sum07),
        .datab (mult8_aligned),
        .q     (result)
    );

    // Sharpen: входная яркость смещена на -128, сумма весов равна 1.
    wire signed [20:0] intensity = result + 21'sd128;
    assign pixel_out = (intensity < 0) ? 8'd0 :
                       (intensity > 255) ? 8'd255 : intensity[7:0];
endmodule