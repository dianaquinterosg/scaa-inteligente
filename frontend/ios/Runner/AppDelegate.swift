import AVFoundation
import Flutter
import Speech
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let speechOutput = SpeechOutput()
  private let dictation = Dictation()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ScaaSpeechOutput") {
      let channel = FlutterMethodChannel(name: "scaa/speech_output", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler(speechOutput.handle)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ScaaDictation") {
      let channel = FlutterMethodChannel(name: "scaa/dictation", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { [weak self] call, result in
        guard let self else {
          result(FlutterError(code: "unavailable", message: nil, details: nil))
          return
        }
        if call.method == "listen" { self.speechOutput.stop() }
        self.dictation.handle(call, result: result)
      }
    }
  }
}

@MainActor
private final class SpeechOutput: NSObject, @preconcurrency AVSpeechSynthesizerDelegate {
  private let synthesizer = AVSpeechSynthesizer()
  private var current: AVSpeechUtterance?

  override init() {
    super.init()
    synthesizer.delegate = self
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "speak" else { result(FlutterMethodNotImplemented); return }
    guard let text = call.arguments as? String, !text.isEmpty,
          let voice = AVSpeechSynthesisVoice(language: "es-ES") else {
      result(FlutterError(code: "speech_unavailable", message: nil, details: nil))
      return
    }
    current = nil
    synthesizer.stopSpeaking(at: .immediate)
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
      try session.setActive(true)
    } catch {
      result(FlutterError(code: "speech_unavailable", message: nil, details: nil))
      return
    }
    let sentence = AVSpeechUtterance(string: text)
    sentence.voice = voice
    current = sentence
    synthesizer.speak(sentence)
    result(nil)
  }

  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
    finish(utterance)
  }

  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
    finish(utterance)
  }

  func stop() {
    if let utterance = current {
      synthesizer.stopSpeaking(at: .immediate)
      finish(utterance)
    }
  }

  private func finish(_ utterance: AVSpeechUtterance) {
    guard current === utterance else { return }
    current = nil
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
  }
}

@MainActor
private final class Dictation {
  private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "es-ES"))
  private let engine = AVAudioEngine()
  private var input: SFSpeechAudioBufferRecognitionRequest?
  private var task: SFSpeechRecognitionTask?
  private var result: FlutterResult?
  private var sessionID: UUID?
  private var deadline: DispatchWorkItem?
  private var audioActive = false
  private var tapInstalled = false
  private var transcript = ""

  func handle(_ call: FlutterMethodCall, result reply: @escaping FlutterResult) {
    switch call.method {
    case "listen":
      guard self.result == nil, let recognizer,
            recognizer.isAvailable, recognizer.supportsOnDeviceRecognition else {
        reply(error("unavailable"))
        return
      }
      let id = UUID()
      sessionID = id
      self.result = reply
      SFSpeechRecognizer.requestAuthorization { [weak self] status in
        DispatchQueue.main.async {
          guard let self, self.sessionID == id else { return }
          guard status == .authorized else {
            self.complete(self.error("permission"))
            return
          }
          self.requestMicrophone(id: id)
        }
      }
    case "finish":
      endAudio()
      reply(nil)
    case "cancel":
      complete(nil)
      reply(nil)
    default:
      reply(FlutterMethodNotImplemented)
    }
  }

  private func requestMicrophone(id: UUID) {
    let onPermission: @Sendable (Bool) -> Void = { [weak self] granted in
      DispatchQueue.main.async {
        guard let self, self.sessionID == id else { return }
        if granted { self.start(id: id) }
        else { self.complete(self.error("permission")) }
      }
    }
    if #available(iOS 17.0, *) {
      AVAudioApplication.requestRecordPermission(completionHandler: onPermission)
    } else {
      AVAudioSession.sharedInstance().requestRecordPermission(onPermission)
    }
  }

  private func start(id: UUID) {
    guard let recognizer, recognizer.isAvailable, recognizer.supportsOnDeviceRecognition else {
      complete(error("unavailable"))
      return
    }
    let audio = AVAudioSession.sharedInstance()
    do {
      try audio.setCategory(.record, mode: .measurement)
      try audio.setActive(true)
      audioActive = true
      let node = engine.inputNode
      let format = node.outputFormat(forBus: 0)
      guard format.sampleRate > 0 && format.channelCount > 0 else {
        complete(error("unavailable"))
        return
      }
      let input = SFSpeechAudioBufferRecognitionRequest()
      input.requiresOnDeviceRecognition = true
      input.shouldReportPartialResults = true
      self.input = input
      node.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
        input.append(buffer)
      }
      tapInstalled = true
      engine.prepare()
      try engine.start()
      task = recognizer.recognitionTask(with: input) { [weak self] output, failure in
        let text = output?.bestTranscription.formattedString
        let isFinal = output?.isFinal == true
        let failed = failure != nil
        DispatchQueue.main.async {
          guard let self, self.sessionID == id else { return }
          if let text { self.transcript = text }
          if isFinal { self.complete(self.transcript) }
          else if failed { self.complete(self.error("failed")) }
        }
      }
      let deadline = DispatchWorkItem { [weak self] in self?.endAudio() }
      self.deadline = deadline
      DispatchQueue.main.asyncAfter(deadline: .now() + 15, execute: deadline)
    } catch {
      complete(self.error("unavailable"))
    }
  }

  private func stopEngine() {
    engine.stop()
    if tapInstalled {
      engine.inputNode.removeTap(onBus: 0)
      tapInstalled = false
    }
  }

  private func endAudio() {
    guard let id = sessionID else { return }
    guard let input else { complete(nil); return }
    stopEngine()
    input.endAudio()
    deadline?.cancel()
    let deadline = DispatchWorkItem { [weak self] in
      guard let self, self.sessionID == id else { return }
      self.complete(self.transcript)
    }
    self.deadline = deadline
    DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: deadline)
  }

  private func complete(_ value: Any?) {
    guard let reply = result else { return }
    sessionID = nil
    result = nil
    deadline?.cancel()
    deadline = nil
    stopEngine()
    task?.cancel()
    task = nil
    input = nil
    transcript = ""
    if audioActive {
      try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
      audioActive = false
    }
    reply(value)
  }

  private func error(_ code: String) -> FlutterError {
    FlutterError(code: code, message: nil, details: nil)
  }
}
