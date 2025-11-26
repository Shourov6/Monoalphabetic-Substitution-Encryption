
ORG 0100H

JMP start

newline                EQU 0AH   
cret                   EQU 0DH   
bcksp                  EQU 08H   


; 
; Hard-coded string:
;
hardcoded_string       DB      'Oh hi there! This is an encrypted message', cret, newline, '$'


input_string           DB      259 dup ('$')    
                                                  

message_welcome        DB      newline, 'Welcome to the monoalphabetic encryption system! ', cret, newline
                       DB      'Please choose how you wish to proceed:', cret, newline
                       DB      '1- Enter string as input (max: 256 chars)', cret, newline
                       DB      '2- Use hard-coded string', cret, newline, '$'

message_using_hc       DB      '===============================', cret, newline
                       DB      'USING YOUR HARDCODED STRING' , cret, newline
                       DB      '===============================', cret, newline, '$'
                       
message_using_input    DB      '===============================', cret, newline
                       DB      'Please enter your string below' , cret, newline
                       DB      '===============================', cret, newline, '$'
                       
message_try_again      DB      cret, newline, 'Give it one more try? (y/n)', cret, newline, '$'

message_press_key      DB      'Press any key to exit...$'                      

message_display_org    DB      cret, newline, 'Your original string: $'                       
message_display_enc    DB      cret, 'Encrypted message: $'
message_display_dec    DB      cret, 'Decrypted message: $'
message_encrypting     DB      'Encrypting...$'
message_decrypting     DB      'Decrypting...$'
                       


encryption_table_lower DB      97 dup (' '), 'qwertyuiopasdfghjklzxcvbnm'  
decryption_table_lower DB      97 dup (' '), 'kxvmcnophqrszyijadlegwbuft'  

                                   
encryption_table_upper DB      65 dup (' '), 'QWERTYUIOPASDFGHJKLZXCVBNM'  
decryption_table_upper DB      65 dup (' '), 'KXVMCNOPHQRSZYIJADLEGWBUFT'



start:                 
  
                       LEA     DX, message_welcome
                       MOV     AH, 09
                       INT     21H                    
                       MOV     AH, 0
                       INT     16H
                       CMP     AL, '2'        
                       JE      use_hc
                       CMP     AL, '1'        
                       JNE     start
                       CALL    get_input
                       JMP     start_process
                       
use_hc:                LEA     DX, message_using_hc
                       MOV     AH, 09
                       INT     21H
                       LEA     SI, hardcoded_string 
                       
                                                                                        
start_process:


                       LEA     DX, message_display_org
                       MOV     AH, 09          
                       INT     21H             
                       LEA     DX, SI
                       MOV     AH, 09          
                       INT     21H             
                       
                                                                                                                      
             
                       LEA     DX, message_encrypting   
                       MOV     AH, 09
                       INT     21H
                       MOV     AH, 1           
                       CALL    encrypt_decrypt 


                       LEA     DX, message_display_enc
                       MOV     AH, 09          
                       INT     21H             
                       LEA     DX, SI
                       MOV     AH, 09          
                       INT     21H             


                       LEA     DX, message_decrypting    
                       MOV     AH, 09
                       INT     21H
                       MOV     AH, 0           
                       CALL    encrypt_decrypt 
                    

                       LEA     DX, message_display_dec
                       MOV     AH, 09         
                       INT     21H             
                       LEA     DX, SI
                       MOV     AH, 09          
                       INT     21H


try_again:             LEA     DX, message_try_again    
                       MOV     AH, 09
                       INT     21H
                       MOV     AH, 0
                       INT     16H
                       CMP     AL, 'y'
                       JE      start
                       CMP     AL, 'n'
                       JNE     try_again
                       
                    

                       LEA     DX, message_press_key
                       MOV     AH, 09
                       INT     21H
                       MOV     AH, 0           
                       INT     16H            
                    
                       RET   
   
   

encrypt_decrypt        PROC    NEAR
                       PUSH    SI
next_char:             MOV     AL, [SI]
                	   CMP     AL, '$'         
                	   JE      end_of_string
                	   	 
                	   CMP     AL, ' '        
        	           JNE     cont           
	                   CALL    omit_space      
                       JMP     next_char       
                       	
cont:                  CALL    enc_dec_char
    	               INC     SI	
            	       JMP     next_char
end_of_string:         POP     SI
                       RET            
encrypt_decrypt        ENDP


      
omit_space             PROC    NEAR    
                       PUSH    SI              
	                                           
omit_space_loop:       MOV     AL, [SI+1]      
                       MOV     [SI+1], ' '      
                       MOV     [SI], AL
                       INC     SI
                       CMP     [SI-1], '$'                      
                       JNE     omit_space_loop
                       POP     SI  
                       RET
omit_space             ENDP    
                   
                   
                   

enc_dec_char           PROC    NEAR
                       PUSH    BX    
                       CMP     AL, 'a'       
                       JB      check_upper_char
                       CMP     AL, 'z'
                       JA      skip_char
                       CMP     AH, 1          
                       JE      encrypt_lower_char
                       CMP     AH, 0         
                       JNE     skip_char
                       LEA     BX, decryption_table_lower
                       JMP     translate_char                     
encrypt_lower_char:	   LEA     BX, encryption_table_lower 
                	   JMP     translate_char                	
check_upper_char:      CMP     AL, 'A'
                       JB      skip_char
                       CMP     AL, 'Z'
                       JA      skip_char
                       CMP     AH, 1        
                	   JE      encrypt_upper_char
                	   CMP     AH, 0          
                       JNE     skip_char
                       LEA     BX, decryption_table_upper
                       JMP     translate_char 
encrypt_upper_char:    LEA     BX, encryption_table_upper	
translate_char:        XLATB
	                   MOV     [SI], AL	                		
skip_char:             POP     BX
                       RET
enc_dec_char           ENDP




get_input              PROC    NEAR
                       LEA     DX, message_using_input
                       MOV     AH, 09
                       INT     21H
                       LEA     SI, input_string
                       MOV     AH, 1
                       MOV     CX, 255                   
                       JMP     input_loop
backspace_entered:     INC     CX             
input_loop:            INT     21H                                                      
                       MOV     [SI], AL
                       CMP     AL, bcksp
                       JNE     cont_input                     
                       CMP     SI, offset input_string  
                       JE      input_loop                        
                       MOV     [SI], ' '
                       CALL    omit_space
                       DEC     SI                      
                       JMP     backspace_entered                                            
cont_input:            INC     SI
                       CMP     AL, cret
                       JE      terminate_string                   
                       LOOP    input_loop                                                   
terminate_string:      MOV     [SI-1], cret
                       MOV     [SI], newline
                       MOV     [SI+1], '$'
                       LEA     SI, input_string
                       RET
get_input              ENDP
        
end
       