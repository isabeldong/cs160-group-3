// Live speech-to-text for coordinator voice notes — the web counterpart of
// SpeechTranscriber.swift, using the Web Speech API (Chrome, Edge, Safari; not Firefox).

interface RecognitionResult { readonly isFinal: boolean; readonly 0: { transcript: string } }
interface RecognitionEvent { readonly resultIndex: number; readonly results: ArrayLike<RecognitionResult> }
interface Recognition {
  lang: string; continuous: boolean; interimResults: boolean
  onresult: ((e: RecognitionEvent) => void) | null
  onerror: ((e: { error: string }) => void) | null
  onend: (() => void) | null
  start(): void; stop(): void
}
type RecognitionCtor = new () => Recognition

export function useSpeech(onTranscript: (text: string) => void) {
  const isRecording = ref(false)
  const errorMessage = ref<string | null>(null)
  const w = typeof window === 'undefined' ? undefined : (window as unknown as { SpeechRecognition?: RecognitionCtor; webkitSpeechRecognition?: RecognitionCtor })
  const Ctor = w?.SpeechRecognition ?? w?.webkitSpeechRecognition
  const supported = !!Ctor
  let recognition: Recognition | null = null

  function start(current: string) {
    errorMessage.value = null
    if (!Ctor) {
      errorMessage.value = "This browser can't transcribe speech. You can type the update instead."
      return
    }
    const prefix = current ? current + ' ' : ''
    let finals = ''
    recognition = new Ctor()
    recognition.lang = 'en-US'
    recognition.continuous = true
    recognition.interimResults = true
    recognition.onresult = (e) => {
      let interim = ''
      for (let i = e.resultIndex; i < e.results.length; i++) {
        const r = e.results[i]!
        if (r.isFinal) finals += r[0].transcript
        else interim += r[0].transcript
      }
      onTranscript((prefix + finals + interim).replace(/\s+/g, ' ').trim())
    }
    recognition.onerror = (e) => {
      errorMessage.value = e.error === 'not-allowed' || e.error === 'service-not-allowed'
        ? 'Microphone access is turned off for this site. You can type the update instead.'
        : e.error === 'no-speech' ? null : "Couldn't record. You can type the update instead."
    }
    recognition.onend = () => { isRecording.value = false; recognition = null }
    try {
      recognition.start()
      isRecording.value = true
    } catch {
      errorMessage.value = "Couldn't start recording. You can type the update instead."
    }
  }

  function stop() {
    recognition?.stop()
    isRecording.value = false
  }

  onBeforeUnmount(stop)
  return { isRecording, errorMessage, supported, start, stop }
}
