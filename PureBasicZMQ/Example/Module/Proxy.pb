;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

EnableExplicit

IncludeFile "../../Core/Enums.pbi"
IncludeFile "../../Core/ZeroMQWrapper.pbi"

UseModule ZeroMQWrapper

Global lpszCurrentDir.s = GetCurrentDirectory()

; Libzmq version (x86/x64)
CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
  Global lpszLibZmqDir.s = "Library/x64"
  Global lpszLibZmqDll.s = lpszCurrentDir + lpszLibZmqDir + "/libzmq.dll"
  
  SetCurrentDirectory(lpszCurrentDir + lpszLibZmqDir)
CompilerElse
  Global lpszLibZmqDir.s = "Library/x86"
  Global lpszLibZmqDll.s = lpszCurrentDir + lpszLibZmqDir + "/libzmq.dll"  
  
  SetCurrentDirectory(lpszCurrentDir + lpszLibZmqDir)
CompilerEndIf

Global Frontend.i
Global Backend.i
Global Control.i

ProcedureC TestZmqProxyProc(vData.i)
  PrintN("Proxy started")
  ZmqProxy::Steerable(Frontend, Backend, 0, Control)
  PrintN("Proxy stopped")
EndProcedure

If DllOpen(lpszLibZmqDll)
  OpenConsole()
  
  Define Context.i = ZmqContext::New()
  
  Frontend = ZmqSocket::Socket(Context, #ZMQ_ROUTER)
  Backend = ZmqSocket::Socket(Context, #ZMQ_DEALER)
  Control = ZmqSocket::Socket(Context, #ZMQ_PAIR)
  Define ControlPeer.i = ZmqSocket::Socket(Context, #ZMQ_PAIR)
  
  ZmqSocket::SetsockoptInt(Frontend, #ZMQ_LINGER, 0)
  ZmqSocket::SetsockoptInt(Backend, #ZMQ_LINGER, 0)
  ZmqSocket::SetsockoptInt(Control, #ZMQ_LINGER, 0)
  ZmqSocket::SetsockoptInt(ControlPeer, #ZMQ_LINGER, 0)
  
  ZmqSocket::Bind(Frontend, "tcp://*:1710")
  ZmqSocket::Bind(Backend, "tcp://*:1711")
  ZmqSocket::Bind(Control, "inproc://proxy-control")
  ZmqSocket::Connect(ControlPeer, "inproc://proxy-control")
  
  PrintN("Frontend: tcp://*:1710")
  PrintN("Backend: tcp://*:1711")
  
  Define threadProxy.i = ZmqHelper::Threadstart(@TestZmqProxyProc(), 0)
  
  Delay(500)
  
  Define lpszTerminate.s = "TERMINATE"
  ZmqSocket::Send(ControlPeer, lpszTerminate, Len(lpszTerminate), 0)
  
  Delay(200)
  ZmqHelper::Threadclose(threadProxy)
  
  ZmqSocket::Close(ControlPeer)
  ZmqSocket::Close(Control)
  ZmqSocket::Close(Backend)
  ZmqSocket::Close(Frontend)
  ZmqContext::Shutdown(Context)
  
  Input()
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 14
; Folding = -
; EnableXP
; Executable = ..\..\ModuleProxy.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
