;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

DeclareModule ZmqApiCache
  XIncludeFile "Enums.pbi"
  XIncludeFile "ApiTypes.pbi"
  
  Global Table.ZmqApiT
  Global Dll.i
  
  Declare.i Resolve(dllInstance.i)
  Declare Clear()
EndDeclareModule

Module ZmqApiCache
  ; <summary>
  ; Clear
  ; </summary>
  ; <returns>Returns void.</returns>
  Procedure Clear()
    ClearStructure(@Table, ZmqApiT)
    Dll = 0
  EndProcedure
  
  ; <summary>
  ; Resolve
  ; </summary>
  ; <param name="dllInstance">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Resolve(dllInstance.i)
    If IsLibrary(dllInstance) = 0
      Clear()
      ProcedureReturn #False
    EndIf
    
    Clear()
    Dll = dllInstance
    
    Table\Errno = GetFunction(dllInstance, "zmq_errno")
    Table\Strerror = GetFunction(dllInstance, "zmq_strerror")
    Table\Version = GetFunction(dllInstance, "zmq_version")
    Table\Has = GetFunction(dllInstance, "zmq_has")
    
    Table\CtxNew = GetFunction(dllInstance, "zmq_ctx_new")
    Table\CtxTerm = GetFunction(dllInstance, "zmq_ctx_term")
    Table\CtxShutdown = GetFunction(dllInstance, "zmq_ctx_shutdown")
    Table\CtxSet = GetFunction(dllInstance, "zmq_ctx_set")
    Table\CtxGet = GetFunction(dllInstance, "zmq_ctx_get")
    
    Table\Socket = GetFunction(dllInstance, "zmq_socket")
    Table\SocketMonitor = GetFunction(dllInstance, "zmq_socket_monitor")
    Table\Bind = GetFunction(dllInstance, "zmq_bind")
    Table\UnBind = GetFunction(dllInstance, "zmq_unbind")
    Table\Recv = GetFunction(dllInstance, "zmq_recv")
    Table\Send = GetFunction(dllInstance, "zmq_send")
    Table\SendConst = GetFunction(dllInstance, "zmq_send_const")
    Table\SendBuffer = Table\Send
    Table\SendConstBuffer = Table\SendConst
    Table\Connect = GetFunction(dllInstance, "zmq_connect")
    Table\DisConnect = GetFunction(dllInstance, "zmq_disconnect")
    Table\Setsockopt = GetFunction(dllInstance, "zmq_setsockopt")
    Table\SetsockoptPtr = Table\Setsockopt
    Table\Getsockopt = GetFunction(dllInstance, "zmq_getsockopt")
    Table\Close = GetFunction(dllInstance, "zmq_close")
    
    Table\MsgInit = GetFunction(dllInstance, "zmq_msg_init")
    Table\MsgInitSize = GetFunction(dllInstance, "zmq_msg_init_size")
    Table\MsgInitData = GetFunction(dllInstance, "zmq_msg_init_data")
    Table\MsgSend = GetFunction(dllInstance, "zmq_msg_send")
    Table\MsgRecv = GetFunction(dllInstance, "zmq_msg_recv")
    Table\MsgClose = GetFunction(dllInstance, "zmq_msg_close")
    Table\MsgMove = GetFunction(dllInstance, "zmq_msg_move")
    Table\MsgCopy = GetFunction(dllInstance, "zmq_msg_copy")
    Table\MsgData = GetFunction(dllInstance, "zmq_msg_data")
    Table\MsgSize = GetFunction(dllInstance, "zmq_msg_size")
    Table\MsgMore = GetFunction(dllInstance, "zmq_msg_more")
    Table\MsgGet = GetFunction(dllInstance, "zmq_msg_get")
    Table\MsgSet = GetFunction(dllInstance, "zmq_msg_set")
    Table\MsgGets = GetFunction(dllInstance, "zmq_msg_gets")
    
    Table\Poll = GetFunction(dllInstance, "zmq_poll")
    
    Table\Proxy = GetFunction(dllInstance, "zmq_proxy")
    Table\ProxySteerable = GetFunction(dllInstance, "zmq_proxy_steerable")
    
    Table\Z85Encode = GetFunction(dllInstance, "zmq_z85_encode")
    Table\Z85Decode = GetFunction(dllInstance, "zmq_z85_decode")
    Table\CurveKeypair = GetFunction(dllInstance, "zmq_curve_keypair")
    Table\CurvePublic = GetFunction(dllInstance, "zmq_curve_public")
    
    Table\StopwatchStart = GetFunction(dllInstance, "zmq_stopwatch_start")
    Table\StopwatchIntermediate = GetFunction(dllInstance, "zmq_stopwatch_intermediate")
    Table\StopwatchStop = GetFunction(dllInstance, "zmq_stopwatch_stop")
    Table\Sleep = GetFunction(dllInstance, "zmq_sleep")
    Table\Threadstart = GetFunction(dllInstance, "zmq_threadstart")
    Table\Threadclose = GetFunction(dllInstance, "zmq_threadclose")
    
    ProcedureReturn #True
  EndProcedure
EndModule
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 5
; Folding = -
; EnableXP
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField4 = 1.0.0
