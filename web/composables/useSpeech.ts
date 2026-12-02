// Live speech-to-text for coordinator voice notes — the web counterpart of
// SpeechTranscriber.swift, using the Web Speech API (Chrome, Edge, Safari; not Firefox).
//
// Browsers differ a lot here, so the transcript is rebuilt defensively:
// - Each event's text comes from the whole results list, not just from resultIndex
//   (Safari doesn't keep resultIndex reliable and can restart the list mid-session).
// - Recognition ends on its own after a pause (Safari quickly, Chrome after a while).
//   Until the user taps stop, a new session starts and the text so far is kept.

interface RecognitionResult { readonly isFinal: boolean; readonly 0: { transcript: string } }
interface RecognitionEvent { readonly resultIndex: number; readonly results: ArrayLike<RecognitionResult> }
interface Recognition {
  lang: string; continuous: boolean; interimResults: boolean
  onresult: ((e: RecognitionEvent) => void) | null
  onerror: ((e: { error: string }) => void) | null
  onend: (() => void) | null
  start(): void; stop(): void; abort(): void
}
type RecognitionCtor = new () => Recognition

const join = (...parts: string[]) => parts.join(' ').replace(/\s+/g, ' ').trim()
const sentence = (t: string) => (t.trim() && !/[.!?]$/.test(t.trim()) ? t.trim() + '.' : t.trim())

export function useSpeech(onTranscript: (text: string) => void, onStopped?: (text: string) => void) {
  const isRecording = ref(false)
  const errorMessage = ref<string | null>(null)
  const w = typeof window === 'undefined' ? undefined : (window as unknown as { SpeechRecognition?: RecognitionCtor; webkitSpeechRecognition?: RecognitionCtor })
  const Ctor = w?.SpeechRecognition ?? w?.webkitSpeechRecognition
  const supported = !!Ctor

  let recognition: Recognition | null = null
  let wanted = false // true from tap-to-start until tap-to-stop
  let committed = '' // text from earlier sessions (and the typed note we started from)
  let session = '' // text from the current session
  let heardAnything = false
  let restarts = 0

  const current = () => join(committed, session)

  function fail(message: string) {
    errorMessage.value = message
    wanted = false
  }

  function startSession() {
    const rec = new Ctor!()
    recognition = rec
    rec.lang = navigator.language || 'en-US'
    rec.continuous = true
    rec.interimResults = true
    session = ''
    rec.onresult = (e) => {
      let text = ''
      for (let i = 0; i < e.results.length; i++) {
        const r = e.results[i]!
        // A final result ends at a pause: treat it as a sentence so drafting can split it.
        text += ' ' + (r.isFinal ? sentence(r[0].transcript) : r[0].transcript)
      }
      text = join(text)
      // The list started over inside this session: keep what it had before.
      if (text && session && !text.startsWith(session.slice(0, 8)) && text.length < session.length / 2) {
        committed = join(committed, session)
      }
      session = text
      if (text) { heardAnything = true; restarts = 0 }
      onTranscript(current())
    }
    rec.onerror = (e) => {
      if (e.error === 'no-speech' || e.error === 'aborted') return
      if (e.error === 'not-allowed' || e.error === 'service-not-allowed') {
        fail('Microphone or dictation is turned off for this site. Allow it in the browser (in Safari, also turn on Dictation in System Settings), or type the note.')
      } else if (e.error === 'network') {
        fail("This browser can't reach its speech service. Try Chrome or Safari, or type the note.")
      } else if (e.error === 'audio-capture') {
        fail('No microphone found. Type the note instead.')
      } else {
        fail("Couldn't record. Type the note instead.")
      }
    }
    rec.onend = () => {
      if (recognition !== rec) return
      committed = join(committed, sentence(session))
      session = ''
      // Ended by itself after a pause: keep listening until the user taps stop.
      if (wanted && restarts < 5) {
        restarts++
        try { startSession(); return } catch { /* fall through and stop */ }
      }
      finish()
    }
    rec.start()
  }

  function finish() {
    committed = join(committed, sentence(session))
    session = ''
    recognition = null
    const wasRecording = isRecording.value
    isRecording.value = false
    wanted = false
    if (!wasRecording) return
    if (!heardAnything && !errorMessage.value) errorMessage.value = "Didn't catch anything. Try again closer to the mic, or type the note."
    onTranscript(committed)
    onStopped?.(committed)
  }

  function start(existing: string) {
    errorMessage.value = null
    if (!Ctor) {
      errorMessage.value = "This browser can't transcribe speech. Type the note instead."
      return
    }
    committed = existing.trim()
    session = ''
    heardAnything = false
    restarts = 0
    wanted = true
    try {
      startSession()
      isRecording.value = true
    } catch {
      fail("Couldn't start recording. Type the note instead.")
    }
  }

  /** Stop and keep everything heard so far; the browser sends any last words before ending. */
  function stop() {
    if (!recognition) return
    wanted = false
    const rec = recognition
    rec.stop()
    // Some browsers never fire `end` after stop(); don't leave the button stuck on "Listening".
    setTimeout(() => { if (recognition === rec) finish() }, 1500)
  }

  onBeforeUnmount(() => {
    wanted = false
    recognition?.abort()
    recognition = null
  })
  return { isRecording, errorMessage, supported, start, stop }
}
