	
	#include "hcs12.inc"	
CmdLineLen	equ	5
CR		equ	$0D
LF		equ	$0A
speed		equ	$3D
		org	$1000
;Declare storage byte variables
freq		ds.b	1
next		ds.b	1
numofblinks	ds.b	2
xdrop		ds.b	2
LEDout		ds.b	1				;value sent to LED
Clockcount	ds.b	1				;Counter for clock
prompt		dc.b	"Enter a frequency in BPS:",CR,LF,0
inbuf		ds.b	cmdLineLen			;
prompt2		dc.b	"Enter a frequency in BPM:",CR,LF,0
inbuf2		ds.b	cmdLineLen			;
		org	$1100
;Start of the code
		sei					;set interrupt
		jsr	Setclock			;jump to subroutine to set clock
		jsr	setport				;jump to subroutine to set ports
		cli					;clear interrupts
		jmp	loop				;jump to infinite loop
		
Setclock	nop
		movw	#ISRCode,UserRTI		;loads UserRTI with the ISRcode created interrupt
		movb	#$71,RTICTL			;changes the clock cycle (ms)
		bset	CRGINT,#$80			;
		bclr	freq,#$FF			;
		rts

Setport		movb	#0,DDRH				;set all pins of PortH for reading/input
		movb	#$FF,DDRB			;set B for output
		movb	#$2F,DDRP			;turn off 7 - segment
		movb	#$2F,PTP			;turn off 7 - segment
		bset	DDRJ,$02			;set PJ1 as an ouput
		bclr	PTJ,$02				;set PJ1 to '0' to create common ground
		rts					;

loop		nop					;
		bra	loop				;
;Interrupt Loop for the clock and shifting LED
ISRcode		inc	Clockcount			;increment the counter
		ldaa	Clockcount			;load the counter for comparing
		cmpa	freq				;compare the counter
		blo	isrexit				;branch if the value is lower than counter loop
		movb	#0,Clockcount			;set clock back to 0
		ldaa	PTH				;load in the DIP switch values
		cmpa	#$80				;compare to see if its bps
		beq	bps				;branch to shift left
		cmpa	#$01				;compare to see if its bpm
		beq	bpm				;branch to shift right
		jsr	light				;jump to subroutine light
		bra	isrexit				;branch to exit interrupt
bpm		jsr	newfreq2			;jump to subroutine decrem
		bra	isrexit				;branch to exit interrupt
bps		jsr	newfreq1			;jump to subroutine increm
		bra	isrexit				;branch to exit (don't really need this line)
isrexit		movb	LEDout,PTB			;sets the value in LEDout to display on the LEDs
		movb	LEDout,PTP			;
		bset	CRGFLG,#$80			;resets CRGFLG
		rti					;return from interrupt

newfreq1	ldd 	#prompt				;
		jsr	[printf,pcr]			;
		ldd	#cmdLineLen			;
		pshd					;
		ldd	#inbuf				;
		call	[GetCmdLine,pcr]		;
		leas	2,sp				;
;ASCII to Hex		
		ldaa	inbuf				;load in first read value
		suba	#$30				;take away ASCII comand
		ldab	inbuf+1				;load in second read value
		cmpb	#$30				;see if it is an ASCII character
		blo	climax				;if ASCII character wasn't read, branch to end
		stab	next				;store accumulator a at next value	
		ldab	#$A				;load b to multiply a by 10
		mul					;
		ldaa	next				;load accumulator b with previous value
		suba	#$30
		aba					;
		ldab	inbuf+2				;
		cmpb	#$30				;
		blo	climax				;
		stab	next				;
		ldab	#$A				;
		mul					;
		ldaa	next				;
		suba	#$30				;
		aba					;
;convert blinks per second entered to work with clock cycle
climax		staa	numofblinks+1			;
		ldd	#speed				;factor for our given clock cycle
		clr	numofblinks			;clears the msb of the value since we cant take anything past 255
		ldx	numofblinks			;loads only lsb now into x for dividing
		idiv					;divides to get a number for the loop counter
		stx	xdrop				;stores the value in x so a can retrieve
		ldaa	xdrop+1				;
		staa	freq				;stores the value at the loop counter
		swi					;
		rts					;return from subroutine

newfreq2	ldd 	#prompt2				;
		jsr	[printf,pcr]			;
		ldd	#cmdLineLen			;
		pshd					;
		ldd	#inbuf2				;
		call	[GetCmdLine,pcr]		;
		leas	2,sp				;
;ASCII to Hex		
		ldaa	inbuf2				;load in first read value
		suba	#$30				;take away ASCII comand
		ldab	inbuf2+1			;load in second read value
		cmpb	#$30				;see if it is an ASCII character
		blo	finish				;if ASCII character wasn't read, branch to end
		stab	next				;store accumulator a at next value	
		ldab	#$A				;load b to multiply a by 10
		mul					;
		ldaa	next				;load accumulator b with previous value
		suba	#$30
		aba					;
		ldab	inbuf2+2				;
		cmpb	#$30				;
		blo	finish				;
		stab	next				;
		ldab	#$A				;
		mul					;
		ldaa	next				;
		suba	#$30				;
		aba					;
;convert blinks per minute entered to work with clock cycle
finish		ldab	#$C8				;loads accumulator B with 200
		mul					;multiplies A and B (A was value read in)
		ldx	#$3C				;loads X with 60
		idiv					;divides to get down to BPS
		stx	numofblinks			;
		ldaa	#speed				;loads A with multiple of clock
		ldab	#$64				;loads B to multiple clock by 100
		mul					;
		idiv					;divides clock to get an estimated clock time
		stx	xdrop				;stores clock time at location to retrieve
		ldaa	xdrop+1				;loads accumulator to move (could just use movb but idk)
		staa	freq				;stores accumulator a at the location of the loop counter for the clock
		swi					;stops to switch back the switch
		rts					;return from subroutine
;will change eventually but just taken from lab 4 currently on lighting the LED
light		ldaa	LEDout				;load LEDout to light LEDs
		cmpa	#0				;compare
		beq	invert				;branch to invert if all the bits are 0
		cmpa	#$FF				;compare
		beq	invert				;branch to invert if all the bits are 1
		movb	#0,LEDout			;set LEDout to 0
invert		com	LEDout				;1's complement to invert LEDout
		rts					;return from subroutine
