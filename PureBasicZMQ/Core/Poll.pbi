;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Prototype Function
PrototypeC.i ZmqPollFunc(*items.ZmqPollItemT, nitems.i, timeout.l)

; Zmq Function Declare

; <summary>
; ZmqPoll
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*items">struct</param>
; <param name="nitems">integer</param>
; <param name="timeout">long</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqPoll(dllInstance.i, *items.ZmqPollItemT, nitems.i, timeout.l)
  Protected.i lResult
  Protected.ZmqPollFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_poll")
    
    If pFuncCall > 0
      lResult = pFuncCall(*items, nitems, timeout)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 5
; Folding = -
; EnableXP
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField4 = 1.0.0
