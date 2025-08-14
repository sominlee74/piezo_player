# Simple Piezo Music Player

## English README
* Korean README is after English README.

This is a small project to make a simple music player with FPGA board(Zybo Z7-20) and passive Piezo module(maybe small speaker also possible) using Verilog and embedded C programming in Vivado 2024.2 and Vitis Unified IDE 2024.2.

Originally I was inspired by @FPGADude 's [Star Wars Imperial March Song](https://github.com/FPGADude/Digital-Design/tree/main/FPGA%20Projects/Star%20Wars%20Imperial%20March%20Song). I made more general player of verilog and C code with reading music data from MicroSD Card built in Zybo Zy-20 board.

For now, this code requires Zybo Z7 board because of accessing MicroSD Card, but I would update the feature to use general MicroSD Card Reader(SPI) module.

Music data file, *music.txt* and slide(written in Korean)is stored in miscellaneous directory. I will add English slide later.

## Run
1. Copy the music.txt file to the root folder of the MicroSD memory card, and insert it into the Zybo Z7-20 board
2. Vivado files are in "vivado_2024_2\peizo_player_zybo" director.
3. Vitis files are in "vitis_2024_2" director.
4. build platform and build and run application in vitis

Enjoy the music!


## Korean README
이 프로젝트는 FPGA 보드(Zybo Z7-20)와 패시브 피에조 모듈(작은 스피커 모듈도 가능할 듯?)을 사용하여 Verilog 및 임베디드 C 프로그래밍으로 간단한 음악 플레이어를 만든 mini project입니다. 개발도구로는 Vivado 2024.2와 Vitis Unified IDE 2024.2를 사용했습니다.

원래 이 프로젝트는 @FPGADude의 [Star Wars Imperial March Song](https://github.com/FPGADude/Digital-Design/tree/main/FPGA%20Projects/Star%20Wars%20Imperial%20March%20Song)에서 영감을 받았습니다. Zybo Zy-20 보드에 내장된 MicroSD 카드에서 음악 데이터를 읽는 Verilog 및 C 코드로 구성된 일반적인 플레이어를 제작했습니다.

현재 이 코드는 MicroSD 카드 리더기가 필요해서 Zybo Z7 보드를 사용했지만, 나중에 범용적인 SPI방식 아두이노/STM32용도의 MicroSD 카드 리더 모듈을 사용할 수 있도록 기능을 업데이트할 계획입니다.

음악 데이터 파일인 *music.txt*와 슬라이드(한국어로 작성됨)는 miscellaneous 디렉토리에 저장되어 있습니다. 영어 슬라이드는 나중에 추가할 예정입니다.

## 실행하기
1. MicroSD 메모리 카드의 root폴더에 music.txt 파일을 복사하고, Zybo Z7-20보드에 꼽아둡니다
2. Vivado에서 hardware export는 따로 안해도 될 것 같습니다(Vitis platform 폴더 안에 이미 있을 것임)
3. Vitis에서 platform을 build가 정상적으로 되는 지 확인 한 후에, application을 build 하고 run하시면 됩니다.

음악을 즐겨보세요!
