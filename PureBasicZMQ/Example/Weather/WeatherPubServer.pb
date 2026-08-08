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

Global lpszServerAddr.s = "tcp://*:1692"

Global lpszJsonWeather.s = ""

If DllOpen(lpszLibZmqDll)
  OpenConsole()
    
  Print("Enter OpenWeatherMap API Key and Press Return: ")
  Define WeatherApiKey.s = Input()
  
  Define HttpRequest = HTTPRequest(#PB_HTTP_Get, "https://api.openweathermap.org/data/2.5/weather?q=Taiwan&appid=" + WeatherApiKey)
  
  If HttpRequest
    lpszJsonWeather = HTTPInfo(HttpRequest, #PB_HTTP_Response)
    
    FinishHTTP(HttpRequest)
  EndIf
  
  If lpszJsonWeather = ""
    PrintN("Weather fetch failed or empty response.")
  Else
    Define Context.i = ZmqContext::New()
    Define Socket.i = ZmqSocket::Socket(Context, #ZMQ_PUB)
    Define Rc.i = ZmqSocket::Bind(Socket, lpszServerAddr)
    
    If Rc <> 0
      PrintN("Bind failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
    Else
      PrintN("Bind an IP address: " + lpszServerAddr)
      
      ; Allow subscribers time to connect (slow joiner).
      Delay(200)
      
      While 1
        Define lpszTopic.s = "weather"
        
        If ZmqSocket::Send(Socket, lpszTopic, Len(lpszTopic), #ZMQ_SNDMORE) = -1
          PrintN("Send topic failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
        ElseIf ZmqSocket::Send(Socket, lpszJsonWeather, Len(lpszJsonWeather), 0) = -1
          PrintN("Send message failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
        Else
          PrintN("Published weather JSON (" + Str(Len(lpszJsonWeather)) + " chars)")
        EndIf
        
        Delay(1000)
      Wend
    EndIf
    
    ZmqSocket::Close(Socket)
    ZmqContext::Shutdown(Context)
  EndIf
  
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 6.12 LTS (Windows - x64)
; CursorPosition = 33
; FirstLine = 14
; Folding = -
; EnableXP
; Executable = ..\..\ModuleWeatherPubServer.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
