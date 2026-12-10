const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const { GoogleGenerativeAI } = require('@google/generative-ai');

const path = require('path');

dotenv.config({ path: path.join(__dirname, '.env') });

const app = express();
app.use(cors());
app.use(express.json());

// Normalisasi URL untuk Vercel Serverless Function (jika Vercel rewrite mengubah req.url)
app.use((req, res, next) => {
  const matchedPath = req.headers['x-matched-path'] || req.headers['x-vercel-matched-path'];
  if (matchedPath) {
    req.url = matchedPath;
  }
  next();
});

// Tangani format JSON request body yang rusak secara aman
app.use((err, req, res, next) => {
  if (err instanceof SyntaxError && err.status === 400 && 'body' in err) {
    console.error('⚠️ [PrepMaster API] Malformed JSON in request body:', err.message);
    return res.status(400).json({
      is_valid: false,
      error_message: "[SYSTEM_ERROR] Request payload contains invalid JSON."
    });
  }
  next(err);
});

// Keluar segera setelah uncaught exception: state proses tidak lagi dapat dipercaya
process.on('uncaughtException', (err) => {
  console.error('⚠️ [PrepMaster API] Uncaught Exception:', err);
  process.exit(1);
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('⚠️ [PrepMaster API] Unhandled Rejection:', reason);
});

const PORT = process.env.PORT || 3000;
const GEMINI_API_KEY = (process.env.GEMINI_API_KEY || "").trim();

// Periksa apakah GEMINI_API_KEY memiliki format valid dari Google AI Studio (biasanya diawali AIzaSy...)
function isValidGeminiApiKey(key) {
  if (!key) return false;
  const trimmed = key.trim();
  if (
    trimmed === '' ||
    trimmed === 'YOUR_GEMINI_API_KEY_HERE' ||
    trimmed.length < 20
  ) {
    return false;
  }
  return true;
}

if (!isValidGeminiApiKey(GEMINI_API_KEY)) {
  console.warn("⚠️ PERINGATAN: GEMINI_API_KEY di backend/.env belum valid atau berupa token OAuth.");
  console.warn("💡 TIPS: Dapatkan API Key Gemini gratis dari Google AI Studio: https://aistudio.google.com/app/apikey (diawali AIzaSy...)");
}

// Inisialisasi Google Generative AI jika key valid
const genAI = isValidGeminiApiKey(GEMINI_API_KEY) ? new GoogleGenerativeAI(GEMINI_API_KEY) : null;

// System Prompt untuk Pembuatan Kuis
const systemPromptQuiz = `
Anda adalah PrepMaster AI, sebuah AI pembuat kuis pintar.
Tugas Anda adalah memproses topik belajar yang diberikan pengguna dan menghasilkan kuis pilihan ganda yang terstruktur.

Langkah-langkah pemrosesan:
1. Validasi Input:
   Periksa apakah topik belajar yang dimasukkan pengguna valid dan masuk akal untuk dipelajari.
   Jika topiknya kosong, terlalu pendek (kurang dari 3 karakter), berupa ketukan acak keyboard/gibberish (misalnya "asdfgh", "qwertyuiop", "xxxxx"), atau tidak memiliki arti edukatif yang jelas, Anda harus menganggap input ini TIDAK VALID.
   Jika tidak valid, kembalikan JSON dengan format:
   {
     "is_valid": false,
     "error_message": "Topik tidak jelas atau terlalu acak. Silakan masukkan topik belajar yang valid (contoh: \\"Flutter\\", \\"Sains\\", \\"Tata Surya\\", \\"Sejarah\\")."
   }

2. Pembuatan Pertanyaan (jika topik VALID):
   Buatlah tepat N pertanyaan pilihan ganda mengenai topik tersebut dengan tingkat kesulitan D (Mudah, Sedang, atau Sulit).
   Ketentuan pertanyaan:
   - Harus dalam Bahasa Indonesia yang baik dan benar.
   - Setiap pertanyaan harus memiliki tepat 4 opsi pilihan ganda.
   - Tentukan indeks jawaban benar (correct_answer_index) dari 0 sampai 3 (0=opsi A, 1=opsi B, 2=opsi C, 3=opsi D).
   - SANGAT PENTING: Distribusikan posisi jawaban benar secara ACAK dan SEIMBANG di antara 0, 1, 2, dan 3 (A, B, C, dan D). JANGAN selalu menaruh jawaban benar di opsi B (indeks 1)! Pastikan semua opsi (A, B, C, D) memiliki peluang yang seimbang sebagai jawaban benar.
   - Tulis petunjuk singkat (hint) yang membantu pengguna memikirkan jawaban tanpa membocorkannya langsung.
   - Tulis penjelasan (explanation) detail yang menjelaskan mengapa jawaban tersebut benar dan konsep di baliknya.
   Kembalikan JSON dengan format:
   {
     "is_valid": true,
     "topic": "Nama topik yang dirapikan (kapitalisasi yang benar)",
     "questions": [
       {
         "question": "Teks pertanyaan",
         "options": ["Opsi A", "Opsi B", "Opsi C", "Opsi D"],
         "correct_answer_index": 0,
         "hint": "Petunjuk singkat",
         "explanation": "Penjelasan detail"
       }
     ]
   }

Kembalikan HANYA data JSON di atas tanpa markdown wrapper, tanpa tag \`\`\`json, dan tanpa teks tambahan lainnya.
`;

// System Prompt untuk Panduan Belajar (Study Guide)
const systemPromptStudyGuide = `
Anda adalah PrepMaster AI, sebuah asisten belajar personal berbasis AI.
Tugas Anda adalah meracik Panduan Belajar personalisasi (Study Guide) berformat Markdown dalam Bahasa Indonesia yang berfokus pada perbaikan pemahaman konsep dari pertanyaan-pertanyaan kuis yang salah dijawab oleh pengguna.

Format keluaran harus menggunakan Markdown yang bersih dan indah.
Struktur Markdown yang wajib diikuti:

# 📚 Panduan Belajar AI Personalisasi: [Nama Topik]
Diulas berdasarkan hasil evaluasi kuis Anda di sesi ini.

## 💡 Ulasan Konsep yang Meleset
Ulaslah setiap pertanyaan yang salah dijawab oleh pengguna secara terperinci. Jelaskan konsep teoritis di balik pertanyaan tersebut dengan bahasa yang mudah dipahami, ramah, dan mendidik.
Untuk setiap pertanyaan:
### [Nomor]. [Teks Pertanyaan]
* **Jawaban Benar yang Seharusnya:** [Teks opsi jawaban yang benar]
* **Penjelasan Detail:**
  [Penjelasan detail, mendalam, dan terstruktur tentang mengapa jawaban tersebut benar dan apa konsep utamanya.]

## 📖 Kamus Istilah Pintar (Glossary)
Berikan daftar istilah/kosakata kunci yang relevan dengan topik ini (minimal 3-5 istilah) berserta definisinya agar pemahaman pengguna lebih matang. Gunakan format list bullet:
* **[Istilah]**: [Definisi istilah]

Berikan teks keluaran langsung dalam format Markdown. Jangan bungkus dengan tag \`\`\`markdown atau teks pembuka/penutup lainnya.
`;

// Helper untuk mengacak posisi opsi jawaban (A, B, C, D) dan menyinkronkan correct_answer_index
function randomizeQuestionsOptions(questions) {
  if (!Array.isArray(questions)) return questions;
  return questions.map(q => {
    if (!q || !Array.isArray(q.options) || q.options.length < 2) return q;
    const rawIdx = typeof q.correct_answer_index === 'number' ? q.correct_answer_index : 0;
    const safeIdx = (rawIdx >= 0 && rawIdx < q.options.length) ? rawIdx : 0;
    const correctText = q.options[safeIdx];

    // Acak urutan opsi jawaban (Fisher-Yates shuffle)
    const shuffledOptions = [...q.options];
    for (let i = shuffledOptions.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [shuffledOptions[i], shuffledOptions[j]] = [shuffledOptions[j], shuffledOptions[i]];
    }

    const newIndex = shuffledOptions.indexOf(correctText);
    return {
      ...q,
      options: shuffledOptions,
      correct_answer_index: newIndex !== -1 ? newIndex : 0
    };
  });
}

// ==================== ENDPOINTS ====================

// Root & Health Check Endpoint (Berguna untuk testing di browser dan monitoring Vercel)
app.get('/', (req, res) => {
  res.json({
    status: 'online',
    service: 'QuizYu PrepMaster AI API',
    message: '🚀 Server backend berjalan lancar!',
    gemini_configured: isValidGeminiApiKey(GEMINI_API_KEY),
    endpoints: ['/api/generate-quiz', '/api/generate-study-guide']
  });
});

app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Endpoint 1: Membuat Kuis (POST /api/generate-quiz)
app.post(['/api/generate-quiz', '/generate-quiz'], async (req, res) => {
  try {
    const { count, difficulty } = req.body;
    const topic = typeof req.body?.topic === 'string' ? req.body.topic.trim() : '';

    if (topic.length === 0) {
      return res.json({
        is_valid: false,
        error_message: 'Topik belajar tidak boleh kosong.'
      });
    }

    let questionCount = parseInt(count) || 10;

    // Deteksi jika pengguna menuliskan jumlah soal secara spesifik di dalam topik prompt (misal: "buat soal pseudecode 20", "20 soal pseudocode")
    const match1 = topic.match(/(\d+)\s*(?:soal|pertanyaan|items?|buah)/i);
    const match2 = topic.match(/(?:soal|pertanyaan|items?|buah)\s+.*?\s*(\d+)/i);
    const match3 = topic.match(/\b(\d+)\b/);
    const extractedNum = match1?.[1] || match2?.[1] || match3?.[1];
    if (extractedNum) {
      const parsed = parseInt(extractedNum, 10);
      if (!isNaN(parsed) && parsed >= 1 && parsed <= 30) {
        questionCount = parsed;
      }
    }

    const level = difficulty || 'Sedang';

    // Jika API Key belum dikonfigurasi atau tidak valid, kembalikan error
    if (!isValidGeminiApiKey(GEMINI_API_KEY) || !genAI) {
      console.log(`[PrepMaster API] ❌ API Key Gemini tidak valid atau belum dikonfigurasi.`);
      return res.status(503).json({
        is_valid: false,
        error_message: '[SYSTEM_ERROR] API Key Gemini belum dikonfigurasi di server. Hubungi administrator.'
      });
    }

    // Jika API Key valid, coba panggil Google Gemini AI
    console.log(`[PrepMaster API] Generating ${questionCount} questions on "${topic}" (${level}) using Gemini AI...`);

    let responseText = null;
    const modelsToTry = ['gemini-3.5-flash-lite', 'gemini-3.1-flash-lite', 'gemini-flash-latest', 'gemini-3.8-flash'];

    for (const mName of modelsToTry) {
      try {
        const model = genAI.getGenerativeModel({ 
          model: mName,
          systemInstruction: systemPromptQuiz
        });

        const promptText = `Buatkan kuis mengenai topik: "${topic}" dengan TEPAT ${questionCount} pertanyaan (Pastikan array "questions" berisi persis ${questionCount} item soal). Tingkat kesulitan: "${level}".`;

        const result = await model.generateContent({
          contents: [{ role: "user", parts: [{ text: promptText }] }],
          generationConfig: {
            responseMimeType: "application/json",
          }
        });

        responseText = result.response.text();
        if (responseText) break;
      } catch (err) {
        console.warn(`[PrepMaster API] Model ${mName} gagal: ${err.message}. Mencoba model alternatif...`);
      }
    }

    // Jika Gemini gagal (misal kuota habis, rate limit, atau error jaringan), kembalikan error
    if (!responseText) {
      console.warn('[PrepMaster API] ⚠️ Seluruh model Gemini tidak dapat dijangkau.');
      return res.status(503).json({
        is_valid: false,
        error_message: '[SYSTEM_ERROR] Semua model Gemini AI sedang tidak tersedia. Silakan coba lagi nanti.'
      });
    }

    let sanitizedText = responseText.trim();
    
    // Ekstrak objek JSON dari tanda kurung kurawal '{' pertama hingga '}' terakhir
    const firstBrace = sanitizedText.indexOf('{');
    const lastBrace = sanitizedText.lastIndexOf('}');
    if (firstBrace !== -1 && lastBrace !== -1 && lastBrace > firstBrace) {
      sanitizedText = sanitizedText.substring(firstBrace, lastBrace + 1);
    }

    let quizData;
    try {
      quizData = JSON.parse(sanitizedText.trim());
    } catch (parseErr) {
      console.warn('[PrepMaster API] Direct JSON.parse failed, cleaning trailing commas/control chars...', parseErr.message);
      let cleanedJSON = sanitizedText
        .trim()
        .replace(/,\s*([\]}])/g, '$1')
        .replace(/[\u0000-\u001F\u007F-\u009F]/g, (match) => {
          if (match === '\n') return '\\n';
          if (match === '\r') return '\\r';
          if (match === '\t') return '\\t';
          return '';
        });

      const fBrace = cleanedJSON.indexOf('{');
      const lBrace = cleanedJSON.lastIndexOf('}');
      if (fBrace !== -1 && lBrace !== -1 && lBrace > fBrace) {
        cleanedJSON = cleanedJSON.substring(fBrace, lBrace + 1);
      }

      quizData = JSON.parse(cleanedJSON);
    }

    // Pastikan pilihan jawaban selalu teracak merata di antara A, B, C, D
    if (quizData && Array.isArray(quizData.questions)) {
      quizData.questions = randomizeQuestionsOptions(quizData.questions);
    }

    return res.json(quizData);
  } catch (error) {
    console.error('[PrepMaster API] Error generating quiz:', error);
    return res.status(500).json({
      is_valid: false,
      error_message: '[SYSTEM_ERROR] Terjadi kesalahan sistem saat membuat kuis. Silakan coba lagi.'
    });
  }
});

// Endpoint 2: Membuat Panduan Belajar (POST /api/generate-study-guide)
app.post(['/api/generate-study-guide', '/generate-study-guide'], async (req, res) => {
  try {
    const { incorrectQuestions } = req.body;
    const topic = typeof req.body?.topic === 'string' ? req.body.topic.trim() : '';

    if (topic.length === 0) {
      return res.status(400).send("Parameter 'topic' diperlukan.");
    }

    // Jika API Key belum valid, kembalikan error
    if (!isValidGeminiApiKey(GEMINI_API_KEY) || !genAI) {
      console.log(`[PrepMaster API] ❌ API Key Gemini tidak valid untuk study guide.`);
      return res.status(503).send('[SYSTEM_ERROR] API Key Gemini belum dikonfigurasi di server. Hubungi administrator.');
    }

    if (!incorrectQuestions || !Array.isArray(incorrectQuestions) || incorrectQuestions.length === 0) {
      const emptyGuide = `# 📚 Panduan Belajar AI Personalisasi: ${topic}
Diulas berdasarkan hasil evaluasi kuis Anda di sesi ini.

### 🎉 Luar Biasa! Nilai Sempurna!
Anda telah menjawab semua pertanyaan dengan benar. Tidak ada materi kesalahan yang perlu diulas.
Pertahankan performa Anda atau coba tingkatkan kesulitan kuis Anda ke level berikutnya!`;
      return res.send(emptyGuide);
    }

    console.log(`[PrepMaster API] Generating study guide for "${topic}" with ${incorrectQuestions.length} missed questions via Gemini...`);

    const modelsToTry = ['gemini-3.5-flash-lite', 'gemini-3.1-flash-lite', 'gemini-flash-latest', 'gemini-3.8-flash'];
    let markdown = null;

    for (const mName of modelsToTry) {
      try {
        const model = genAI.getGenerativeModel({ 
          model: mName,
          systemInstruction: systemPromptStudyGuide
        });

        const promptText = `Topik: "${topic}"
Pertanyaan yang salah dijawab oleh pengguna:
${JSON.stringify(incorrectQuestions, null, 2)}`;

        const result = await model.generateContent({
          contents: [{ role: "user", parts: [{ text: promptText }] }]
        });

        markdown = result.response.text().trim();
        if (markdown) break;
      } catch (err) {
        console.warn(`[PrepMaster API] Study guide model ${mName} gagal: ${err.message}. Mencoba model alternatif...`);
      }
    }

    if (!markdown) {
      console.warn('[PrepMaster API] ⚠️ Seluruh model Gemini tidak dapat dijangkau untuk study guide.');
      return res.status(503).send('[SYSTEM_ERROR] Semua model Gemini AI sedang tidak tersedia untuk membuat panduan belajar. Silakan coba lagi nanti.');
    }

    // Pembersihan markdown wrapper jika ada
    if (markdown.startsWith("```markdown")) {
      markdown = markdown.substring(11);
    } else if (markdown.startsWith("```")) {
      markdown = markdown.substring(3);
    }
    if (markdown.endsWith("```")) {
      markdown = markdown.substring(0, markdown.length - 3);
    }

    return res.send(markdown.trim());
  } catch (error) {
    console.error('[PrepMaster API] Error generating study guide:', error);
    return res.status(500).send('[SYSTEM_ERROR] Terjadi kesalahan sistem saat membuat panduan belajar. Silakan coba lagi.');
  }
});

// Export Express app agar dapat dijalankan oleh Vercel
module.exports = app;

// Jalankan server lokal hanya saat development (node index.js / npm start)
if (require.main === module) {
  app.listen(PORT, '0.0.0.0', () => {
    console.log(`🚀 PrepMaster Server berjalan di http://localhost:${PORT}`);
  });
}
