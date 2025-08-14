/******************************************************************************
 * Copyright (C) 2023 Advanced Micro Devices, Inc. All Rights Reserved.
 * SPDX-License-Identifier: MIT
 ******************************************************************************/
/*
 * helloworld.c: simple test application
 *
 * This application configures UART 16550 to baud rate 9600.
 * PS7 UART (Zynq) is not initialized by this application, since
 * bootrom/bsp configures it to baud rate 115200
 *
 * ------------------------------------------------
 * | UART TYPE   BAUD RATE                        |
 * ------------------------------------------------
 *   uartns550   9600
 *   uartlite    Configurable only in HW design
 *   ps7_uart    115200 (configured by bootrom/bsp)
 */

#include "platform.h"
#include "xil_printf.h"
#include <stdio.h>
#include <xil_types.h>
#include <xstatus.h>

#include "sleep.h"
#include "xgpio.h"

#include "ff.h"
#include "xil_cache.h"
#include "xparameters.h" /* SDK generated parameters */
#include "xplatform_info.h"
#include "xsdps.h" /* SD device driver */

/************************** Function Prototypes ******************************/
int FileOpen(void);
int FileReadLine(TCHAR *line);
int FileClose(void);
int getPitchLength(TCHAR *line, char *pitch, unsigned *length);
int getFreq(char *pitch, unsigned int *freq);
void initializeButtons(void);
int play(void);
/************************** Variable Definitions *****************************/
static FIL fil; /* File object */
static FATFS fatfs;
/*
 * To test logical drive 0, FileName should be "0:/<File name>" or
 * "<file_name>". For logical drive 1, FileName should be "1:/<file_name>"
 */
static char FileName[32] = "music.txt";
static char *SD_File;
#define FILE_ERROR -100

/* For Piezo device */
#define PIEZO_BASE_ADDR XPAR_MYIP_PIEZO_PLAYER_ON_ZYBO_0_BASEADDR
unsigned int pitch_freq_div_cnt[12][9] = {
    {3058104, 1529052, 764409, 382234, 191110, 95557, 47778, 23889, 11945},
    {2886836, 1443001, 721501, 360776, 180388, 90192, 45097, 22548, 11274},
    {2724796, 1362027, 681013, 340530, 170265, 85131, 42566, 21283, 10641},
    {2570694, 1285678, 642839, 321419, 160705, 80354, 40176, 20088, 10044},
    {2427184, 1213592, 606722, 303380, 151685, 75843, 37922, 18961, 9480},
    {2290426, 1145475, 572672, 286352, 143172, 71586, 35793, 17897, 8948},
    {2162630, 1081081, 540541, 270270, 135139, 67568, 33784, 16892, 8446},
    {2040816, 1020408, 510204, 255102, 127551, 63776, 31888, 15944, 7972},
    {1926040, 963206, 481556, 240790, 120395, 60197, 30098, 15049, 7525},
    {1818182, 909091, 454545, 227273, 113636, 56818, 28409, 14205, 7102},
    {1715854, 858074, 429037, 214519, 107259, 53629, 26815, 13407, 6704},
    {1619695, 809848, 404957, 202478, 101239, 50619, 25310, 12655, 6327},
};

volatile unsigned int *piezo_cntr = (volatile unsigned int *)PIEZO_BASE_ADDR;

/* Button */
#define BTN_ADDR XPAR_AXI_GPIO_0_BASEADDR
#define BTN_CHANNEL 1 // channel은 1부터 시작
#define BTN0 1
#define BTN3 8
XGpio_Config *cfg_ptr;
XGpio btn_device;

int main(void) {
  init_platform();

  int Status;
  u16 button_data;

  xil_printf(" Piezo Music PlayerStart!\r\n");

  // button initialize
  initializeButtons();

  while (1) {
    // open music data File from microSD
    Status = FileOpen();
    if (Status != XST_SUCCESS) {
      xil_printf("Cannot find music.txt file on SD card.\r\n");
      return XST_FAILURE;
    }
    // Play music
    Status = play(); // Read score data from SDCard and play
    xil_printf("Music play is done.\r\n");
    xil_printf("You want to play again? press button BTN0 please.\r\n");
    xil_printf("Want to finish? press button BTN3 please.\r\n");
    // Close file
    FileClose();

    if (Status == EOF) {
      // xil_printf("End of File.\r\n");
    } else {
      xil_printf("Error happens while playing.\r\n");
      return XST_FAILURE;
    }

    button_data = 0;
    while ((button_data != BTN0) && (button_data != BTN3)) {
      button_data = XGpio_DiscreteRead(&btn_device, BTN_CHANNEL);
    }

    if (button_data == BTN3) {
      xil_printf("Program finished. Please power off.\r\n");
      cleanup_platform();
      return XST_SUCCESS;
    }
  }
}

void initializeButtons(void) {
  cfg_ptr = XGpio_LookupConfig(BTN_ADDR);
  XGpio_CfgInitialize(&btn_device, cfg_ptr, cfg_ptr->BaseAddress);
  XGpio_SetDataDirection(&btn_device, BTN_CHANNEL, 0b1111); // btn4개
}

int play(void) {
  int Status;
  TCHAR line[100];
  char pitch[10];
  unsigned int length;
  int line_number = 0;
  unsigned freq;

  do {
    line_number++;
    Status = FileReadLine(line);
    if (Status == XST_SUCCESS) {
      int res = getPitchLength(line, pitch, &length);
      if (res < 0)
        continue;
      // xil_printf("%4d: %s, %d\r\n", line_number, pitch, length);
      res = getFreq(pitch, &freq);
      if (res == XST_SUCCESS) {
        piezo_cntr[1] = freq;
        piezo_cntr[2] = length * 100000;
        piezo_cntr[0] = 0x01; // data_valid = 1

        while (piezo_cntr[3]) {
          piezo_cntr[0] = 0x00; // data_valid = 0
        }
      } else {
        xil_printf("freq error: %4d: %s, %d, freq:%d\r\n", line_number, pitch,
                   length, freq);
      }
    }
  } while (Status == XST_SUCCESS);
  return Status;
}

int getFreq(char *pitch, unsigned int *freq) {
  int len = strlen(pitch);
  int scale;
  int octave;
  char first_char = pitch[0];
  switch (first_char) {
  case 'C':
  case 'c':
    scale = 0;
    break;
  case 'D':
  case 'd':
    scale = 2;
    break;
  case 'e':
  case 'E':
    scale = 4;
    break;
  case 'f':
  case 'F':
    scale = 5;
    break;
  case 'g':
  case 'G':
    scale = 7;
    break;
  case 'a':
  case 'A':
    scale = 9;
    break;
  case 'b':
  case 'B':
    scale = 11;
    break;
  case 'm':
  case 'M':
    scale = -1;
    break;
  default:
    scale = -2;
    break;
  }

  if (scale == -1) {
    *freq = 0;
    return XST_SUCCESS;
  } else if (len == 2) {
    octave = pitch[1] - '0';
    *freq = pitch_freq_div_cnt[scale][octave];
    return XST_SUCCESS;
  } else if (len == 3 && (pitch[2] == 's' || pitch[2] == 'S')) {
    octave = pitch[1] - '0';
    scale++;
    *freq = pitch_freq_div_cnt[scale][octave];
    return XST_SUCCESS;
  } else {
    xil_printf("Error happens\r\n");
    return XST_FAILURE;
  }
}

#define DELIM_CHAR " \r\n,"
int getPitchLength(TCHAR *line, char *pitch, unsigned int *length) {
  if (line[0] == '#')
    return -1;

  char *ptr;
  char *next_ptr;
  ptr = strtok_r(line, DELIM_CHAR, &next_ptr);
  if (strlen(ptr) == 0) {
    // xil_printf("empty?\r\n");
    return -1;
  }

  strcpy(pitch, ptr);
  ptr = strtok_r(NULL, DELIM_CHAR, &next_ptr);
  *length = atoi(ptr);

  return 0;
}

int FileOpen(void) {
  FRESULT Res;

  /*
   * To test logical drive 0, Path should be "0:/"
   * For logical drive 1, Path should be "1:/"
   */
  TCHAR *Path = "0:/";

  /*
   * Register volume work area, initialize device
   */
  Res = f_mount(&fatfs, Path, 0);

  if (Res != FR_OK) {
    return XST_FAILURE;
  }

  /*
   * Open file with required permissions.
   * Here - Opening a music data file with read permissions.
   */
  SD_File = (char *)FileName;

  Res = f_open(&fil, SD_File, FA_READ);
  if (Res) {
    return XST_FAILURE;
  }

  return XST_SUCCESS;
}

int FileReadLine(TCHAR *line) {

  if (f_gets(line, 100, &fil))
    return XST_SUCCESS;

  if (f_eof(&fil))
    return EOF;

  if (f_error(&fil))
    return FILE_ERROR;

  return XST_FAILURE;
}

int FileClose(void) {
  TCHAR *Path = "0:/";
  FRESULT Res;
  int error_flag = 0;
  /*
   * Close file.
   */
  Res = f_close(&fil);
  if (Res) {
    xil_printf("Error while f_close()\r\n");
    error_flag = 1;
  }

  Res = f_unmount(Path);
  if (Res) {
    xil_printf("Error while f_umount()\r\n");
    error_flag += 2;
  }

  return (error_flag == 0) ? XST_SUCCESS : XST_FAILURE;
}
