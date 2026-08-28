#!/bin/bash
# ---------------------------------------------------------------
#  Озвучка для сайта «Условное наклонение в турецком»
#
#  Турецкий — голос Yelda (tr_TR), русский — Milena (ru_RU).
#  Запуск:  bash tools/gen-audio.sh
#  Результат: audio/tr/*.mp3 и audio/ru/*.mp3
#
#  Хочешь живой голос вместо системного — запиши mp3 с тем же
#  именем файла и положи в ту же папку. Код сайта сначала ищет
#  файл и только потом включает синтез речи браузера.
# ---------------------------------------------------------------
set -e
cd "$(dirname "$0")/.."
mkdir -p audio/tr audio/ru
MAN=$(mktemp); TMPD=$(mktemp -d)
trap 'rm -rf "$MAN" "$TMPD"' EXIT

# ---------- 1. Собираем манифест: dir <TAB> voice <TAB> slug <TAB> текст ----------
python3 - "$MAN" <<'PY'
import sys
out = open(sys.argv[1], 'w', encoding='utf-8')
def add(d, v, slug, text): out.write(f"{d}\t{v}\t{slug}\t{text}\n")
tr = lambda s, t: add('tr', 'Yelda', s, t)
ru = lambda s, t: add('ru', 'Milena', s, t)

def PE(back):
    return {'ben':'m','sen':'n','o':'','biz':'k',
            'siz':'nız' if back else 'niz','onlar':'lar' if back else 'ler'}
PERS = ['ben','sen','o','biz','siz','onlar']

# --- гармония гласных ---
for slug, w in [('h-gelse','gelse'),('h-gitse','gitse'),('h-gorse','görse'),('h-gulse','gülse'),
                ('h-yapsa','yapsa'),('h-alsa','alsa'),('h-okusa','okusa'),('h-kizsa','kızsa')]:
    tr(slug, w)

# --- шесть форм ---
for slug, w in [('f-gelirsen','gelirsen'),('f-gelsen','gelsen'),('f-gelseydin','gelseydin'),
                ('f-gelmesen','gelmesen'),('f-gelsemmi','Gelsem mi?'),('f-keske','Keşke gelseydin.')]:
    tr(slug, w)

# --- линейка реальности ---
tr('d-real',  'Yarın gelirsen, seni görürüm.')
tr('d-dream', 'Gelsen, seni görürdüm.')
tr('d-late',  'Dün gelseydin, seni görürdüm.')

# --- конструктор: 4 глагола × 6 лиц × знак × время ---
for k, back in [('gel',False),('yap',True),('oku',True),('git',False)]:
    for p in PERS:
        for negf in (False, True):
            for pastf in (False, True):
                neg  = ('ma' if back else 'me') if negf else ''
                cond = 'sa' if back else 'se'
                past = ('ydı' if back else 'ydi') if pastf else ''
                word = k + neg + cond + past + PE(back)[p]
                tr(f"b-{k}-{p}-{'n' if negf else 'a'}-{'past' if pastf else 'now'}", word)

# --- табло реального условия ---
REAL = {
 'gel': {'aor':('gelirsen','gelmezsen'),'now':('geliyorsan','gelmiyorsan'),
         'fut':('geleceksen','gelmeyeceksen'),'past':('geldiysen','gelmediysen')},
 'yap': {'aor':('yaparsan','yapmazsan'),'now':('yapıyorsan','yapmıyorsan'),
         'fut':('yapacaksan','yapmayacaksan'),'past':('yaptıysan','yapmadıysan')},
 'oku': {'aor':('okursan','okumazsan'),'now':('okuyorsan','okumuyorsan'),
         'fut':('okuyacaksan','okumayacaksan'),'past':('okuduysan','okumadıysan')},
 'git': {'aor':('gidersen','gitmezsen'),'now':('gidiyorsan','gitmiyorsan'),
         'fut':('gideceksen','gitmeyeceksen'),'past':('gittiysen','gitmediysen')},
}
for k, tenses in REAL.items():
    for t, (aff, neg) in tenses.items():
        tr(f"r-{k}-{t}-a", aff)
        tr(f"r-{k}-{t}-n", neg)

# --- условие без глагола ---
NOM = [('hazir','hazır',True,False),('ac','aç',True,False),('yorgun','yorgun',True,False),
       ('musait','müsait',False,False),('evde','evde',False,True),('ogrenci','öğrenci',False,True)]
for sl, w, back, vend in NOM:
    for p in PERS:
        tr(f"w-{sl}-{p}", w + ('y' if vend else '') + ('sa' if back else 'se') + PE(back)[p])

# --- keşke ---
for slug, t in [
    ('k-param','Keşke param olsaydı.'),
    ('k-calis','Keşke daha çok çalışsaydım.'),
    ('k-istanbul',"Keşke o yaz İstanbul'a gitseydim."),
    ('k-soz','Keşke o sözü söylemeseydim.'),
    ('k-basla','Keşke iki yıl önce başlasaydım.'),
    ('k-gelseydin','Keşke gelseydin.'),
    ('k-gelmeseydin','Keşke gelmeseydin.'),
    ('k-sorsaydim','Keşke sorsaydım.'),
    ('k-yemeseydim','Keşke bu kadar yemeseydim.')]:
    tr(slug, t)

# --- размышление вслух ---
for slug, t in [('q-gitsem','Gitsem mi?'),('q-sorsam','Sorsam mı?'),
                ('q-arasam','Arasam mı?'),('q-alsak','Alsak mı?')]:
    tr(slug, t)

# --- примеры и готовые фразы ---
for slug, t in [
    ('s-plan','Eğer gelirsen, seni görürüm.'),
    ('s-warn','Gelmezsen, beklerim.'),
    ('s-rain','Yağmur yağıyorsa, şemsiye alırım.'),
    ('v-varsa','Vaktin varsa, konuşalım.'),
    ('v-yoksa','Param yoksa, gitmem.'),
    ('e-with','Eğer istersen, gidelim.'),
    ('e-without','İstersen gidelim.'),
    ('p-istersen','İstersen'),
    ('p-musaitsen','Müsaitsen'),
    ('p-mumkunse','Mümkünse'),
    ('p-gerekirse','Gerekirse'),
    ('p-olursa','Olursa'),
    ('p-sorun','Sorun olmazsa'),
    ('p-yanilmiyorsam','Yanılmıyorsam'),
    ('p-banasorarsan','Bana sorarsan')]:
    tr(slug, t)

# --- русские озвучки блоков ---
ru('n-intro','У меня был сосед по общаге. Турок. Эмре. Каждый вечер он выходил на балкон, закуривал и говорил одну и ту же фразу. Кешке парам олсайды. Полгода я думал, что это присказка. Потом залез в словарь. Кешке — жаль. Парам — мои деньги. Олсайды — если бы были. Были бы у меня деньги. Весь турецкий если бы держится на двух буквах.')
ru('n-garmoniya','Суффикс условия один, но у него два лица. Се и са. Выбирает не настроение, а последняя гласная корня. Если она мягкая — е, и, ё, ю — берёшь се. Если твёрдая — а, ы, о, у — берёшь са. Больше вариантов нет, тема закрыта.')
ru('n-formy','Один корень гель, шесть разных жизней. Гелирсен — реально придёшь. Гельсен — если бы пришёл, но ты не идёшь. Гельсейдин — если бы пришёл тогда, уже поздно. Гельмесен — если бы не приходил. Гельсем ми — может, мне прийти. И кешке гельсейдин — жаль, что не пришёл.')
ru('n-lineyka','Голова и хвост живут в одной реальности. Гелирсен — гёрюрюм. Это реальный план на завтра. Гельсен — гёрюрдюм. Это мечта. Гельсейдин — гёрюрдюм. Это уже поздно. Смешаешь реальность и мечту в одном предложении — турок поморщится, как поморщился мой преподаватель.')
ru('n-konstruktor','Турецкий глагол это конструктор. Порядок кирпичей никогда не меняется. Корень, отрицание, условие, прошлое, лицо. Гель плюс ме плюс се плюс йди плюс м. Получается гельмесейдим. Ни одного неправильного глагола, ни одного исключения.')
ru('n-realnoe','Реальное условие цепляется прямо к времени глагола. Гелирсен — если придёшь вообще или завтра. Гелиёрсан — если ты идёшь прямо сейчас. Геледжексен — если собираешься прийти. Гельдийсен — если ты уже пришёл. И одна неровность: в аористе отрицание это мез, а не ме.')
ru('n-keshke','Кешке ставится в начало, а всю работу делает суффикс сейди. И вот главная ловушка. Кешке гельсейдин — форма положительная, а по-русски это жаль, что ты не пришёл. Турок называет то, чего он хотел. Русский называет то, что случилось. Поэтому знак переворачивается.')
ru('n-bezglagola','Условие цепляется не только к глаголам. Хазырсан — если ты готов. Ачсан — если ты голоден. Йоргунсан — если ты устал. Эвдейсен — если ты дома. После гласной влезает буфер игрек. И вар с йок тоже умеют. Вактин варса — если у тебя есть время. Парам йокса — если у меня нет денег.')
ru('n-eger','Эйер это поворотник. Машина повернёт и без него. Условие уже сидит в хвосте глагола, эйер только предупреждает заранее. Выбрось эйер — смысл не изменится ни на грамм. Выбрось се — предложение развалится.')
ru('n-shpargalka','Коротко. Се и са по гармонии гласных. Гелирсен — гёрюрюм, это реально. Гельсен — гёрюрдюм, это мечта. Гельсейдин — гёрюрдюм, это поздно. Кешке плюс сейди — сожаление, и знак там переворачивается. Эйер можно выбросить. Отрицание всегда впереди суффикса. И условие живёт даже без глагола.')
out.close()
PY

TOTAL=$(wc -l < "$MAN" | tr -d ' ')
echo "▸ Файлов к генерации: $TOTAL"

# ---------- 2. Рендерим (6 потоков) ----------
awk -v d="$TMPD" '{print > (d "/part." (NR%6))}' "$MAN"
worker () {
  local part="$1"
  while IFS=$'\t' read -r dir voice slug text; do
    [ -z "$slug" ] && continue
    say -v "$voice" -o "$TMPD/$slug.aiff" "$text"
    ffmpeg -y -loglevel error -i "$TMPD/$slug.aiff" -codec:a libmp3lame -b:a 64k -ac 1 "audio/$dir/$slug.mp3"
    rm -f "$TMPD/$slug.aiff"
  done < "$part"
}
for f in "$TMPD"/part.*; do worker "$f" & done
wait

echo "✔ Готово: $(ls audio/tr | wc -l | tr -d ' ') турецких, $(ls audio/ru | wc -l | tr -d ' ') русских"
