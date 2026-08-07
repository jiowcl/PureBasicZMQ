;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Poll
    lResult = ZmqApiCache::Table\Poll(*items, nitems, timeout)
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
