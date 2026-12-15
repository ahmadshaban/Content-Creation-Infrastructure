# بنية تحتية لصناعة المحتوى

**Content Creation Infrastructure**

مستودع واحد بيجمع الأدوات المجانية مفتوحة المصدر اللي بنستخدمها في كل خطوة من صناعة المحتوى، من الفكرة لحد الفيديو الجاهز للنشر.

الفكرة: بدل ما نبدأ من الصفر كل مرة، بنبدأ من هنا. كل أداة مكتوب اسمها ولينكها ورخصتها، وكل مرحلة ليها قالب جاهز يتشغل بأمر واحد.

## القواعد الملزمة

1. أدوات مجانية مفتوحة المصدر فقط (MIT / Apache-2.0 / GPL / LGPL / BSD / MPL / Unlicense). مفيش أداة مدفوعة ولا اشتراك.
2. مفيش أي مفتاح API أو توكن أو كلمة سر أو بيانات خاصة جوه أي ملف هنا. لو أداة احتاجت مفتاح، المفتاح يتخزن في ملف إعدادات مستقل بره المستودع (مش مرفوع على Git)، أو في مدير كلمات السر.
3. ترشيد الاستهلاك: أصغر موديل يخدم الغرض، تشغيل على دفعات، وحفظ أي مخرجات عشان ما نعيدهاش.
4. كل مخرجات التشغيل تتحط في مجلد `output/` (مستبعد من Git) عشان المستودع يفضل نضيف.

## خريطة المجلدات

| المجلد | بيغطي إيه | القوالب الجاهزة |
|---|---|---|
| `Scripts/` | توليد الأفكار، البحث، كتابة السكريبت | `prompts.md` |
| `Audio/` | التعليق الصوتي، تحسين الصوت، تحويل الصوت لنص | `voiceover.sh`، `transcribe.sh` |
| `Visuals/` | توليد الصور، إزالة الخلفية، معالجة الصور | `images.py`، `remove_bg.sh` |
| `Video_Automation/` | المونتاج الآلي، الترجمة، إنتاج الفيديو | `assemble.sh`، `subtitles.sh`، `make_video.py`، `pipeline.sh` |

## الأدوات الأساسية في نظرة

| الأداة | الوظيفة | الرخصة | لينك |
|---|---|---|---|
| Ollama | تشغيل موديلات لغوية على جهازك بدون إنترنت أو اشتراك | MIT | https://github.com/ollama/ollama |
| llama.cpp | تشغيل موديلات لغوية بكفاءة على CPU | MIT | https://github.com/ggml-org/llama.cpp |
| SearXNG | محرك بحث مجاني بتجمع نتايج من محركات كتير | AGPL-3.0 | https://github.com/searxng/searxng |
| Perplexica | بحث بالذكاء الاصطناعي مع مصادر | MIT | https://github.com/ItzCrazyKns/Perplexica |
| trafilatura | استخراج نص المقال من صفحة ويب | Apache-2.0 | https://github.com/adbar/trafilatura |
| yt-dlp | تحميل فيديو أو صوت للمراجعة والتفريغ | Unlicense | https://github.com/yt-dlp/yt-dlp |
| fabric | مكتبة أنماط أوامر جاهزة للكتابة والتلخيص | MIT | https://github.com/danielmiessler/fabric |
| Piper | تعليق صوتي محلي سريع | MIT | https://github.com/rhasspy/piper |
| Kokoro | تعليق صوتي بجودة أعلى | Apache-2.0 | https://github.com/hexgrad/kokoro |
| edge-tts | أصوات مايكروسوفت أونلاين مجانًا (يحتاج إنترنت) | LGPL-3.0 | https://github.com/rany2/edge-tts |
| DeepFilterNet | تنظيف الصوت من الضوضاء | MIT أو Apache-2.0 | https://github.com/Rikorose/DeepFilterNet |
| Demucs | فصل الصوت عن الموسيقى | MIT | https://github.com/adefossez/demucs |
| faster-whisper | تحويل الصوت لنص بسرعة | MIT | https://github.com/SYSTRAN/faster-whisper |
| whisper.cpp | تحويل الصوت لنص على أجهزة ضعيفة | MIT | https://github.com/ggml-org/whisper.cpp |
| WhisperX | تفريغ صوت بدقة توقيت عالية | BSD-2-Clause | https://github.com/m-bain/whisperX |
| stable-ts | إنتاج ملفات ترجمة منظمة من Whisper | MIT | https://github.com/jianfch/stable-ts |
| ComfyUI | توليد صور بالموديلات المفتوحة بواجهة عقد | GPL-3.0 | https://github.com/comfyanonymous/ComfyUI |
| Fooocus | توليد صور بسهولة | GPL-3.0 | https://github.com/lllyasviel/Fooocus |
| InvokeAI | توليد وتعديل صور | Apache-2.0 | https://github.com/invoke-ai/InvokeAI |
| rembg | إزالة خلفية الصور | MIT | https://github.com/danielgatis/rembg |
| BiRefNet | إزالة خلفية بدقة أعلى | MIT | https://github.com/ZhengPeng7/BiRefNet |
| Real-ESRGAN | تكبير الصور وتحسينها | BSD-3-Clause | https://github.com/xinntao/Real-ESRGAN |
| Pillow | معالجة الصور بالكود | MIT-CMU | https://github.com/python-pillow/Pillow |
| FFmpeg | المونتاج والتحويل ودمج الترجمة | LGPL-2.1+ أو GPL-2.0+ | https://github.com/FFmpeg/FFmpeg |
| MoviePy | مونتاج بالكود ببايثون | MIT | https://github.com/Zulko/moviepy |
| auto-editor | قص فترات السكوت تلقائيًا | Unlicense | https://github.com/WyattBlue/auto-editor |
| PyAV | قراءة وكتابة الفيديو ببايثون | BSD-3-Clause | https://github.com/PyAV-Org/PyAV |

> ملاحظة: رخصة الكود حاجة، ورخصة الموديل حاجة تانية. موديلات الصور المفتوحة (زي SDXL) ليها شروط استخدام خاصة، لازم تتقرأ قبل الاستخدام التجاري.

## خط الإنتاج الكامل

خمس خطوات، كل خطوة ليها مجلد وقالب:

1. **الفكرة والسكريبت** (`Scripts/`): نولّد 5 أفكار، نختار واحدة، نكتب سكريبت 60 ثانية، ونراجعه.
2. **التعليق الصوتي** (`Audio/voiceover.sh`): تحويل السكريبت لصوت، ثم تنظيف وتوحيد مستوى الصوت.
3. **الصور والمرئيات** (`Visuals/`): توليد أو تجهيز الصور، إزالة الخلفية، توحيد المقاس.
4. **المونتاج** (`Video_Automation/assemble.sh` أو `make_video.py`): تركيب الصور مع الصوت في فيديو.
5. **الترجمة والتسليم** (`Video_Automation/subtitles.sh`): توليد ملف الترجمة من الصوت ودمجه في الفيديو.

الأمر الواحد اللي بيمشي على كل الخطوات: `Video_Automation/pipeline.sh`.

## التجهيز الأول (مرة واحدة)

```bash
# 1) بايثون 3.11 أو أحدث
python3 --version

# 2) FFmpeg
#    ويندوز: winget install Gyan.FFmpeg
#    ماك: brew install ffmpeg
#    لينكس: sudo apt install ffmpeg

# 3) المكتبات اللي القوالب بتستخدمها
pip install pillow moviepy faster-whisper stable-ts rembg kokoro-onnx

# 4) أدوات محلية (اختياري، حسب المرحلة اللي بتشتغل عليها)
#    Piper و llama.cpp و ComfyUI بيتنزلوا من لينكاتهم فوق
```

## بروتوكول التنفيذ لأي طلب محتوى

أي طلب محتوى جديد يبدأ من المستودع ده كقاعدة تنفيذ:

1. حدد المرحلة المطلوبة، وافتح مجلدها واقرأ `README.md` بتاعه.
2. استخدم القالب الجاهز الموجود في المجلد، ومتبدأش من الصفر.
3. لو احتجت أداة مش موجودة هنا، لازم تكون مجانية مفتوحة المصدر، وتتضاف للمجلد المناسب مع رخصتها.
4. شغّل، احفظ المخرجات في `output/`، وسجّل الأمر اللي اشتغل عشان يتكرر.
5. متحطش أي مفتاح أو بيانات خاصة في أي ملف.

## أسئلة سريعة للمبتدئ

**إزاي أشغّل سكريبت `.sh`؟** افتح الطرفية في مجلد المستودع واكتب `bash Video_Automation/assemble.sh --help`. لو ظهر خطأ صلاحيات، اكتب قبله `chmod +x` واسم الملف.

**إزاي أشغّل ملف `.py`؟** `python3 Visuals/images.py --help`.

**محتاج كارت شاشة قوي؟** لأ. الأدوات كلها بتشتغل على CPU، بس بتبقى أبطأ. ابدأ بأصغر موديل.

**الأدوات بتحتاج إنترنت؟** معظمها لأ بعد التحميل الأول. edge-tts وyt-dlp وSearXNG بس اللي بيحتاجوا إنترنت.
