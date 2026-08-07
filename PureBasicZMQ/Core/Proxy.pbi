;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Zmq Function Declare

; <summary>
; ZmqProxy
; </summary>
; <param name="dllInstance">integer</param>
; <param name="frontend">integer</param>
; <param name="backend">integer</param>
; <param name="capture">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqProxy(dllInstance.i, frontend.i, backend.i, capture.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Proxy
    lResult = ZmqApiCache::Table\Proxy(frontend, backend, capture)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqProxySteerable
; </summary>
; <param name="dllInstance">integer</param>
; <param name="frontend">integer</param>
; <param name="backend">integer</param>
; <param name="capture">integer</param>
; <param name="control">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqProxySteerable(dllInstance.i, frontend.i, backend.i, capture.i, control.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\ProxySteerable
    lResult = ZmqApiCache::Table\ProxySteerable(frontend, backend, capture, control)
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
