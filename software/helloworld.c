#include <stdio.h>
#include "platform.h"
#include "xparameters.h"
#include "xil_io.h"
#include "xscugic.h"
#include "xil_exception.h"

#define INT_GEN_BASE_ADDR 0x43C00000U

#define INTC_DEVICE_ID XPAR_SCUGIC_SINGLE_DEVICE_ID
#define INT_GEN_INTR_ID 61U

// Register offsets
#define FPGA_REV_REG  0x00U
#define INT_EN_REG    0x04U
#define INT_CLR_REG   0x08U
#define INT_STAT_REG  0x0CU
#define GEN_INT_REG   0x10U
#define SW_RST_REG    0x14U

static XScuGic Intc;
static volatile unsigned int interrupt_count = 0;

extern char inbyte(void);

// Write register
static void write_reg(unsigned int offset,
                      unsigned int value)
{
    Xil_Out32(INT_GEN_BASE_ADDR + offset, value);
}

// Read register
static unsigned int read_reg(unsigned int offset)
{
    return Xil_In32(INT_GEN_BASE_ADDR + offset);
}

// Interrupt service routine
static void interrupt_handler(void *CallbackRef)
{
    (void)CallbackRef;

    interrupt_count++;

    write_reg(INT_CLR_REG, 1U);

    printf("\r\nInterrupt received!\r\n");
    printf("Interrupt count: %u\r\n",
           interrupt_count);
}

// Configure interrupt controller
static int setup_interrupt(void)
{
    XScuGic_Config *config;
    int status;

    config = XScuGic_LookupConfig(INTC_DEVICE_ID);

    if (config == NULL)
        return XST_FAILURE;

    status = XScuGic_CfgInitialize(
        &Intc, config, config->CpuBaseAddress);

    if (status != XST_SUCCESS)
        return status;

    XScuGic_SetPriorityTriggerType(
        &Intc, INT_GEN_INTR_ID, 0xA0, 0x01);

    status = XScuGic_Connect(
        &Intc,
        INT_GEN_INTR_ID,
        (Xil_InterruptHandler)interrupt_handler,
        NULL);

    if (status != XST_SUCCESS)
        return status;

    XScuGic_Enable(&Intc, INT_GEN_INTR_ID);

    Xil_ExceptionInit();

    Xil_ExceptionRegisterHandler(
        XIL_EXCEPTION_ID_INT,
        (Xil_ExceptionHandler)XScuGic_InterruptHandler,
        &Intc);

    Xil_ExceptionEnable();

    return XST_SUCCESS;
}

// Display menu
static void display_menu(void)
{
    printf("\r\n============================\r\n");
    printf("ECE 520/L - Lab 5\r\n");
    printf("Name: Christian Casarrubias\r\n");
    printf("AXI Interrupt Generator\r\n");
    printf("============================\r\n");

    printf("1 - Generate interrupt\r\n");
    printf("2 - Enable interrupts\r\n");
    printf("3 - Disable interrupts\r\n");
    printf("4 - Clear interrupt\r\n");
    printf("5 - Display registers\r\n");
    printf("6 - Clear interrupt counter\r\n");
    printf("h - Display menu\r\n");
    printf("============================\r\n");
}

// Display register values
static void display_registers(void)
{
    printf("\r\nInterrupt Generator Registers\r\n");

    printf("FPGA_REV_REG: 0x%08X\r\n",
           read_reg(FPGA_REV_REG));

    printf("INT_EN_REG:   0x%08X\r\n",
           read_reg(INT_EN_REG));

    printf("INT_CLR_REG:  0x%08X\r\n",
           read_reg(INT_CLR_REG));

    printf("INT_STAT_REG: 0x%08X\r\n",
           read_reg(INT_STAT_REG));

    printf("GEN_INT_REG:  0x%08X\r\n",
           read_reg(GEN_INT_REG));

    printf("SW_RST_REG:   0x%08X\r\n",
           read_reg(SW_RST_REG));

    printf("Interrupt Count: %u\r\n",
           interrupt_count);
}

// Main program
int main()
{
    char key;

    init_platform();

    // Initial hardware configuration
    write_reg(INT_EN_REG, 0U);
    write_reg(INT_CLR_REG, 1U);

    if (setup_interrupt() != XST_SUCCESS)
    {
        printf("ERROR: GIC setup failed.\r\n");
        cleanup_platform();
        return 1;
    }

    printf("\r\nGIC setup complete.\r\n");

    display_menu();

    while (1)
    {
        key = inbyte();

        switch (key)
        {
            case '1':
                printf("\r\nGenerating interrupt...\r\n");
                write_reg(GEN_INT_REG, 1U);
                break;

            case '2':
                write_reg(INT_EN_REG, 1U);
                printf("\r\nInterrupts enabled.\r\n");
                break;

            case '3':
                write_reg(INT_EN_REG, 0U);
                printf("\r\nInterrupts disabled.\r\n");
                break;

            case '4':
                write_reg(INT_CLR_REG, 1U);
                printf("\r\nInterrupt cleared.\r\n");
                break;

            case '5':
                display_registers();
                break;

            case '6':
                Xil_ExceptionDisable();
                interrupt_count = 0;
                Xil_ExceptionEnable();

                printf("\r\nInterrupt counter cleared.\r\n");
                break;

            case 'h':
            case 'H':
                display_menu();
                break;

            case '\r':
            case '\n':
                break;

            default:
                printf("\r\nInvalid key. Press h for help.\r\n");
                break;
        }
    }

    return 0;
}
