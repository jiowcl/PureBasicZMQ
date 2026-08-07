;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Zmq Function Declare

; <summary>
; ZmqStopwatchStart
; </summary>
; <param name="dllInstance">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqStopwatchStart(dllInstance.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\StopwatchStart
    lResult = ZmqApiCache::Table\StopwatchStart()
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqStopwatchIntermediate
; </summary>
; <param name="dllInstance">integer</param>
; <param name="watch">integer</param>
; <returns>Returns long.</returns>
Procedure.l ZmqStopwatchIntermediate(dllInstance.i, watch.i)
  Protected.l lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\StopwatchIntermediate
    lResult = ZmqApiCache::Table\StopwatchIntermediate(watch)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqStopwatchStop
; </summary>
; <param name="dllInstance">integer</param>
; <param name="watch">integer</param>
; <returns>Returns long.</returns>
Procedure.l ZmqStopwatchStop(dllInstance.i, watch.i)
  Protected.l lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\StopwatchStop
    lResult = ZmqApiCache::Table\StopwatchStop(watch)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqSleep
; </summary>
; <param name="dllInstance">integer</param>
; <param name="seconds">integer</param>
; <returns>Returns void.</returns>
Procedure ZmqSleep(dllInstance.i, seconds.i)
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Sleep
    ZmqApiCache::Table\Sleep(seconds)
  EndIf
EndProcedure

; <summary>
; ZmqThreadstart
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*func">struct</param>
; <param name="arg">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqThreadstart(dllInstance.i, *func.ZmqThreadFnProc, arg.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Threadstart
    lResult = ZmqApiCache::Table\Threadstart(*func, arg)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqThreadclose
; </summary>
; <param name="dllInstance">integer</param>
; <param name="thread">integer</param>
; <returns>Returns void.</returns>
Procedure ZmqThreadclose(dllInstance.i, thread.i)
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Threadclose
    ZmqApiCache::Table\Threadclose(thread)
  EndIf
EndProcedure
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 5
; Folding = -
; EnableXP
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField4 = 1.0.0
