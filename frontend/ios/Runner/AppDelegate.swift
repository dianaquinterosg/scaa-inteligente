import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let speechOutput = SpeechOutput()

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

  private func finish(_ utterance: AVSpeechUtterance) {
    guard current === utterance else { return }
    current = nil
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
  }
}
