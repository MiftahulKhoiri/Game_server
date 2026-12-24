"""Bank Bahasa Inggris SMP (MATERI-2). Semua bacaan karangan sendiri. Jawaban benar ditulis pertama."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _bantu2 import Bank  # noqa: E402

B = Bank("inggris")
topik, mc, tf, fill, match, classify, urut, angka = (B.topik, B.mc, B.tf, B.fill, B.match, B.classify, B.urut, B.angka)
TOPICS, LESSONS, QUESTIONS = B.topics, B.lessons, B.questions

# ================================================================ KELAS 7
topik("introductions", 7, "Introductions", "Seorang tamu dari luar negeri tiba di balai desa. Sambut dia dengan ramah dan perkenalkan Tim Jejak!",
      "Menyimak–berbicara dan membaca: memperkenalkan diri dan orang lain dengan verb be, pronoun, dan sapaan yang tepat",
      "Nice to Meet You!", "Satu kalimat hello bisa membuka persahabatan baru. Mari mulai dengan percaya diri!",
      ["Gunakan I am, you are, he/she/it is, we/they are untuk menyebut identitas.",
       "Sapaan: Good morning (pagi), Good afternoon (siang), Good evening (malam saat bertemu). Good night dipakai saat berpisah atau hendak tidur.",
       "Asal: I am from Sukajati. Usia: I am thirteen years old.",
       "Kata milik: my, your, his, her, our, their.",
       "Nice to meet you dijawab Nice to meet you, too."],
      "Hi, I'm Naya. I'm from Sukajati. This is my friend, Raka. He is good at fixing bikes.",
      "Perkenalan dipakai saat bertemu turis, murid baru, atau teman lomba dari daerah lain.",
      "Dalam bahasa Inggris, usia memakai be, bukan have: I am 13 years old, bukan I have 13 years.")
S = ("Hello, everyone! My name is Oliver Grant. I am from New Zealand. I am forty years old, and I am a bird scientist. "
     "This is my daughter, Ruby. She is twelve. Her hobby is drawing birds, and she always carries a small green notebook. "
     "We are in Sukajati for two weeks. Our room is at Mrs. Lastri's house, near the rice fields. We are happy to be here!")
mc(1, "Where is Oliver from?", ["New Zealand", "Sukajati", "Australia", "England"], "Oliver berkata I am from New Zealand; Sukajati adalah tempat yang ia kunjungi.", "Cari frasa I am from.", S)
mc(1, "What is Ruby's hobby?", ["Drawing birds", "Planting rice", "Cooking dinner", "Collecting stamps"], "Teksnya: Her hobby is drawing birds.", "Cari kata hobby.", S)
mc(2, "The word \"her\" in \"Her hobby\" refers to ...", ["Ruby", "Oliver", "Mrs. Lastri", "the bird"], "Kalimat sebelumnya membicarakan Ruby (She is twelve), jadi her merujuk kepadanya.", "Siapa yang dibicarakan pada kalimat sebelumnya?", S)
angka(1, "How many days will they stay in Sukajati?", 14, "days", "2*7", "Two weeks sama dengan 2 × 7 = 14 hari.", "Satu minggu terdiri atas tujuh hari.", S)
S = ("Raka: Good morning! Are you the new student?\nMei: Yes, I am. My name is Meilani, but please call me Mei.\nRaka: Nice to meet you, Mei. I'm Raka. Where are you from?\n"
     "Mei: I'm from Manado. And who is that?\nRaka: That is Bima. He is in our class, too. He looks serious, but he is really funny.\nMei: Great! I am a bit nervous, so I need funny friends.")
mc(1, "What is Mei's full first name?", ["Meilani", "Manado", "Bima", "Mei Raka"], "Ia berkata My name is Meilani, lalu meminta dipanggil Mei.", "Bedakan nama lengkap dari nama panggilan.", S)
mc(2, "How does Mei feel?", ["A little nervous", "Very angry", "Quite sleepy", "Really bored with school"], "A bit nervous berarti sedikit gugup, sama dengan a little nervous.", "Cari kata sifat setelah I am a bit.", S)
tf(2, "According to Raka, Bima is funny.", True, "Raka berkata he is really funny walaupun Bima terlihat serius.", "Baca bagian setelah kata but.", S)
mc(3, "Why does Mei say \"I need funny friends\"?", ["She wants to feel more relaxed", "She thinks Raka is boring", "She wants to leave the class", "She is writing a joke book"], "Ia gugup sebagai murid baru, jadi teman yang lucu akan membuatnya lebih santai.", "Hubungkan dengan perasaannya pada kalimat yang sama.", S)
S = ("STUDENT CARD\nName: Damar Wijaya\nAge: 13\nClass: 7B\nHome: Sukajati\nHobby: fishing\nFavorite subject: science")
mc(2, "Which sentence about Damar is correct?", ["He is thirteen years old.", "He has thirteen years.", "He is thirteen year old.", "He are thirteen years old."], "Usia memakai he is ... years old.", "Usia memakai verb be, dan subjeknya laki-laki tunggal he.", S)
mc(3, "Damar writes: \"My hobby is ___, and I ___ in class 7B.\"", ["fishing / am", "fish / is", "fishing / are", "science / am"], "Hobinya fishing, dan subjek I berpasangan dengan am.", "Lihat baris Hobby, lalu ingat pasangan I.", S)
mc(1, "You meet your teacher at 7 a.m. You say ...", ["Good morning, Ma'am.", "Good night, Ma'am.", "Good evening, Ma'am.", "See you tomorrow, Ma'am."], "Pukul 7 a.m. adalah pagi hari.", "A.m. berarti sebelum tengah hari.")
mc(1, "A: \"Nice to meet you.\" B: \"...\"", ["Nice to meet you, too.", "I am thirteen, too, thanks.", "Yes, I meet.", "You're welcome."], "Balasan lazim menambahkan too yang berarti juga.", "Balasannya mengulang ucapan yang sama.")
fill(1, "Naya and I ___ classmates.", ["are", "am", "is", "be"], "Naya and I sama dengan we, sehingga memakai are.", "Ganti Naya and I dengan satu kata ganti.")
fill(2, "Raka is my brother. ___ bike is old, but it is fast.", ["His", "Her", "He", "Him"], "Brother adalah saudara laki-laki (he), dan sebelum kata benda dipakai his.", "Kamu butuh kata milik untuk he.")
fill(2, "___ your parents at home?", ["Are", "Is", "Am", "Do"], "Your parents berbentuk jamak, dan kalimat tanya tanpa kata kerja memakai are.", "Parents berarti lebih dari satu orang.")
tf(1, "\"Good night\" is usually said when you leave or go to bed.", True, "Untuk menyapa pada malam hari dipakai Good evening.", "Bedakan menyapa dengan berpamitan.")
tf(2, "\"I have 13 years old\" is a correct English sentence.", False, "Bentuk yang benar adalah I am 13 years old.", "Usia memakai verb be.")
mc(2, "Which question asks about someone's job?", ["What do you do?", "How are you?", "Where are you?", "How do you do it?"], "What do you do? adalah cara umum menanyakan pekerjaan.", "Pertanyaannya tidak memakai kata job secara langsung.")
mc(3, "You want to introduce your sister to your friend. What do you say?", ["Dina, this is my sister, Sari.", "Dina, she sister my Sari.", "Dina, I am my sister, Sari.", "Dina, these is my sister, Sari."], "Untuk memperkenalkan satu orang dipakai this is.", "Untuk satu orang di dekatmu, pakai kata tunjuk tunggal.")
match(1, "Match the questions with the answers.", [("What is your name?", "I'm Dimas."), ("How old are you?", "I'm thirteen."), ("Where are you from?", "I'm from Teluk Biru."), ("How are you?", "I'm fine, thanks.")], "Name menanyakan nama, how old usia, where tempat, dan how keadaan.", "Perhatikan kata tanyanya.")
match(1, "Match the subject with the possessive adjective.", [("I", "my"), ("she", "her"), ("we", "our"), ("they", "their")], "Kata milik mengikuti subjeknya dan diletakkan sebelum kata benda.", "Mulai dari yang paling sering kamu pakai: I.")
classify(1, "Group the expressions.", {"Greeting": ["Hello!", "Good afternoon.", "Good evening."], "Leave-taking": ["Goodbye!", "See you later.", "Good night."]}, "Greeting dipakai saat bertemu, leave-taking saat berpisah.", "Mana yang kamu ucapkan ketika akan pergi?")
classify(2, "Choose the correct form of be.", {"am": ["I ... a student"], "is": ["My father ... a farmer", "The cat ... hungry"], "are": ["You ... my friend", "The books ... new"]}, "I memakai am; satu orang atau benda memakai is; you dan bentuk jamak memakai are.", "Tentukan dahulu apakah subjeknya tunggal atau jamak.")
urut(2, "Arrange the words into a sentence.", ["This", "is", "my", "best", "friend,", "Raka."], "Kalimatnya: This is my best friend, Raka.", "Awali dengan kata tunjuk, akhiri dengan nama.")

topik("daily_routine", 7, "Daily Routine", "Bu Tani ingin membuat jadwal ronda air, tetapi catatannya berbahasa Inggris. Cocokkan jam dan kegiatannya!",
      "Membaca dan berbicara: menjelaskan kebiasaan dengan simple present, keterangan waktu, dan adverb of frequency",
      "Every Single Day", "Apa yang kamu lakukan setiap pagi? Rutinitasmu adalah cerita paling mudah untuk diceritakan dalam bahasa Inggris.",
      ["Simple present dipakai untuk kebiasaan: I wake up at five.",
       "Untuk he, she, it, kata kerja mendapat -s atau -es: she walks, he watches.",
       "Kalimat negatif memakai do not atau does not; setelah does, kata kerja kembali ke bentuk dasar.",
       "Adverb of frequency: always, usually, often, sometimes, rarely, never.",
       "Gunakan at untuk jam, on untuk hari, in untuk bagian hari: at 6 a.m., on Monday, in the morning."],
      "Raka usually rides his bike to school, but on Fridays he walks with Naya.",
      "Kamu dapat menulis jadwal belajar atau menceritakan kebiasaan kepada teman pena.",
      "Akhiran -s pada kata kerja bukan tanda jamak. She runs tetap berarti satu orang.")
S = ("Naya's mornings are busy. She wakes up at 5:00 and makes her bed. At 5:30, she feeds six chickens and collects their eggs. She has breakfast with her family at 6:15. "
     "She usually walks to school at 6:40, but on rainy days her father takes her by motorbike. After school, she always writes in her nature journal. "
     "She never does her homework in front of the TV because it is hard to focus.")
mc(1, "What does Naya do at 5:30?", ["Feeds the chickens", "Makes her bed", "Has breakfast", "Walks to school alone"], "Teks menyebut At 5:30, she feeds six chickens.", "Cari jam 5:30 dalam teks.", S)
mc(2, "How does Naya get to school when it rains?", ["By motorbike", "On foot", "By school bus", "By bicycle"], "Pada hari hujan, ayahnya mengantar dengan motor.", "Cari frasa on rainy days.", S)
mc(2, "Why doesn't Naya study in front of the TV?", ["It is hard to focus there", "The TV is broken", "Her father sleeps there", "She has no homework"], "Alasannya muncul setelah kata because.", "Cari kata because.", S)
angka(2, "How many minutes are there between breakfast and the time she leaves for school?", 25, "minutes", "40-15", "Dari 6:15 sampai 6:40 adalah 25 menit.", "Hitung selisih kedua jam itu.", S)
S = ("RAKA'S WEEK\nDay | After school\nMonday | football practice\nTuesday | helps at the bike shop\nWednesday | football practice\nThursday | free time\nFriday | helps at the bike shop\nSaturday | cleans the yard")
mc(1, "When is Raka free after school?", ["On Thursday", "On Monday", "On Friday", "On Saturday"], "Baris Thursday tertulis free time.", "Cari kata free dalam tabel.", S)
mc(2, "How often does Raka help at the bike shop?", ["Twice a week", "Once a week", "Three times a week", "Every day"], "Ia membantu pada Tuesday dan Friday, jadi dua kali seminggu.", "Hitung baris yang memuat bike shop.", S)
mc(3, "Bima wants to play chess with Raka for two hours after school. What should he say?", ["Are you free on Thursday?", "Let's play on Monday.", "Can you come on Friday?", "How about Wednesday?"], "Hanya Kamis yang kosong; hari lain sudah berisi kegiatan.", "Cocokkan ajakan dengan hari kosong Raka.", S)
S = ("Hi Tom,\nYou asked about my school days. We start at 7:00 and finish at 2:30. We don't have lessons on Sundays. My sister doesn't like mornings; she often misses breakfast. "
     "I sometimes make her a sandwich, so she can eat on the way. In the evening, we help our mother in the shop until eight. Then I read before bed. What about you?\nLove, Dina")
mc(1, "What time does Dina's school finish?", ["2:30", "7:00", "8:00", "12:30"], "Teks: We start at 7:00 and finish at 2:30.", "Cari kata finish.", S)
mc(3, "What kind of person is Dina, based on the letter?", ["Caring", "Lazy", "Selfish", "Careless"], "Ia membuatkan roti lapis untuk adik atau kakaknya dan membantu ibunya.", "Perhatikan apa yang ia lakukan untuk keluarganya.", S)
tf(2, "Dina makes a sandwich for her sister every day.", False, "Teks memakai kata sometimes, artinya kadang-kadang, bukan setiap hari.", "Cari kata keterangan sebelum make.", S)
mc(1, "Which activity do people usually do before sleeping at night?", ["Brush their teeth", "Have lunch", "Go to school", "Eat their breakfast"], "Menyikat gigi lazim dilakukan sebelum tidur malam.", "Pikirkan kebiasaan sehat di malam hari.")
mc(2, "Choose the correct sentence.", ["She watches TV at night.", "She watch TV at night.", "She watching TV at night.", "She watchs TV at night."], "Untuk she, kata watch mendapat akhiran -es.", "Kata yang berakhiran -ch mendapat tambahan dua huruf.")
fill(1, "I have breakfast ___ six o'clock.", ["at", "on", "in", "to"], "Sebelum jam yang pasti dipakai at, misalnya at seven.", "Kata depan ini dipakai untuk waktu yang tepat.")
fill(1, "We play football ___ Saturdays.", ["on", "at", "in", "of"], "Sebelum nama hari dipakai on.", "Kata depan ini sama dengan yang dipakai dalam ... Monday.")
fill(2, "My brother doesn't ___ coffee.", ["drink", "drinks", "drinking", "drank"], "Setelah doesn't, kata kerja kembali ke bentuk dasar.", "Akhiran -s sudah berpindah ke does.")
fill(2, "___ your father work in the field?", ["Does", "Do", "Is", "Are"], "Your father sama dengan he, sehingga pertanyaannya memakai does.", "Ganti your father dengan he.")
tf(1, "\"Never\" means 0% of the time.", True, "Never berarti tidak pernah.", "Bandingkan dengan always.")
tf(2, "\"Rarely\" means almost every day.", False, "Rarely berarti jarang, lawannya often.", "Kata ini dekat maknanya dengan seldom.")
mc(3, "Which sentence means the same as \"Bima is never late\"?", ["Bima is always on time.", "Bima is often late.", "Bima is sometimes on time.", "Bima is usually late."], "Tidak pernah terlambat berarti selalu tepat waktu.", "On time berarti tepat waktu.")
match(1, "Match the clock times.", [("half past six", "6:30"), ("quarter past six", "6:15"), ("quarter to six", "5:45"), ("six o'clock", "6:00")], "Half berarti setengah jam, quarter seperempat jam, past lewat, dan to kurang.", "Quarter sama dengan 15 menit.")
match(1, "Match the verbs with the nouns.", [("brush", "teeth"), ("take", "a shower"), ("ride", "a bike"), ("do", "homework")], "Pasangan kata ini lazim dipakai bersama dalam bahasa Inggris.", "Mulai dari kegiatan dengan sepeda.")
classify(2, "Add -s or -es for \"she\"?", {"-s": ["cook", "read", "walk"], "-es": ["wash", "go", "teach"]}, "Kata berakhiran -sh, -ch, dan go mendapat -es; kebanyakan kata lain mendapat -s.", "Ucapkan bentuknya: washes, walks.")
urut(2, "Arrange the words from the highest to the lowest frequency.", ["always", "usually", "sometimes", "rarely", "never"], "Urutannya dari selalu, biasanya, kadang-kadang, jarang, sampai tidak pernah.", "Mulai dari 100% dan akhiri dengan 0%.")
urut(2, "Arrange the words into a sentence.", ["Raka", "always", "helps", "his", "uncle", "on Fridays."], "Kalimatnya: Raka always helps his uncle on Fridays.", "Adverb of frequency diletakkan sebelum kata kerja utama.")

topik("places", 7, "Places Around Me", "Turis tersesat di antara pasar dan sawah. Peta desanya basah kena hujan. Tunjukkan jalan yang benar!",
      "Membaca dan berbicara: mendeskripsikan tempat, letak benda, dan memberi arah dengan preposition serta there is/are",
      "Where Is It?", "Peta terbaik kadang adalah kalimat yang jelas. Yuk, belajar menunjukkan jalan!",
      ["There is untuk satu benda, there are untuk lebih dari satu.",
       "Preposition of place: in, on, under, next to, between, behind, in front of, opposite.",
       "Arah: go straight, turn left, turn right, go past, cross the bridge.",
       "Adjective diletakkan sebelum noun: a quiet village, bukan a village quiet.",
       "Kalimat sopan untuk bertanya: Excuse me, how do I get to the market?"],
      "Go straight and turn left at the bridge. The market is next to the post office.",
      "Kamu bisa membantu turis, membaca peta kota, atau menjelaskan letak barang.",
      "Opposite berarti di seberang, bukan hanya berlawanan. The bank is opposite the school: bank di seberang sekolah.")
S = ("Sukajati Village is small but lively. There is a big market in the center. The post office is next to the market, and a bakery is between the post office and the clinic. "
     "Behind the market, there are three fish ponds. The school is opposite the clinic. If you want a quiet place, go to the library. "
     "It is upstairs, on the second floor of the village hall, and it has a view of the rice fields.")
mc(1, "What is next to the market?", ["The post office", "The clinic", "The school", "The library"], "Teks: The post office is next to the market.", "Cari frasa next to.", S)
mc(2, "Where is the bakery?", ["Between the post office and the clinic", "Behind the market, next to the fish ponds", "Opposite the village hall", "On the second floor"], "Between ... and ... menunjukkan letak di antara dua tempat.", "Letaknya di antara dua bangunan.", S)
angka(1, "How many fish ponds are there?", 3, "ponds", "3", "Teks menyebut there are three fish ponds, jadi ada 3 kolam ikan.", "Cari angka setelah there are.", S)
mc(3, "Mira feels sick and also wants to buy bread. Which route is the shortest?", ["The clinic and the bakery beside it", "The library, then the fish ponds", "The village hall, then the school", "The market, then the library"], "Bakery berada di samping clinic, jadi kedua keperluannya berdekatan.", "Cari dua bangunan yang ia perlukan, lalu lihat letaknya.", S)
S = ("Tourist: Excuse me, how do I get to the lighthouse?\nDina: Go straight along Harbor Street. Go past the fish market and cross the small bridge. Then turn right.\n"
     "Tourist: Is it far?\nDina: Not really. It's about ten minutes on foot. The lighthouse is on your left, in front of a big tree.\nTourist: Thank you so much!\nDina: You're welcome. Be careful, the bridge is slippery!")
mc(1, "What should the tourist do after crossing the bridge?", ["Turn right", "Turn left", "Go back", "Take a boat"], "Dina berkata cross the small bridge. Then turn right.", "Cari kalimat yang diawali Then.", S)
mc(2, "Why must the tourist be careful?", ["The bridge is slippery", "The market is crowded", "The lighthouse is closed", "The tree is falling"], "Slippery berarti licin, sehingga orang mudah terpeleset.", "Baca ucapan terakhir Dina.", S)
tf(1, "The tourist can walk to the lighthouse in about ten minutes.", True, "On foot berarti berjalan kaki, dan lamanya sekitar sepuluh menit.", "Apa arti on foot?", S)
urut(2, "Put the directions in order.", ["Go straight along Harbor Street.", "Go past the fish market.", "Cross the small bridge.", "Turn right.", "Find the lighthouse on your left."], "Urutannya mengikuti penjelasan Dina dari awal sampai tujuan.", "Ikuti dialognya dari petunjuk pertama.", S)
S = ("My room is on the second floor. There is a wooden desk under the window and a small lamp on the desk. My books are in a blue box beside the bed. "
     "There aren't any posters on the wall, but there are five photos of my friends. My cat's favorite place is behind the door, so please open it slowly!")
mc(1, "Where are the books?", ["In a blue box", "On the desk", "Under the bed", "Behind the door"], "Teks: My books are in a blue box beside the bed.", "Cari kata books.", S)
mc(2, "Why should visitors open the door slowly?", ["The cat likes to stay behind it", "The lamp may fall from it", "The door is very old", "The photos are hanging on the door"], "Kucing suka berada di balik pintu dan bisa terbentur.", "Cari kata sebelum so.", S)
mc(3, "Which sentence is NOT true according to the text?", ["The posters are on the wall.", "The desk is made of wood.", "The lamp is on the desk.", "There are five photos."], "Teks menyebut There aren't any posters, jadi tidak ada poster.", "Perhatikan kata aren't.", S)
mc(1, "Where do people borrow books?", ["At a library", "At a bakery", "At a pharmacy", "At a station"], "Library adalah perpustakaan, tempat meminjam buku.", "Hati-hati: ini bukan toko buku.")
mc(2, "Which sentence is correct?", ["There are two mosques in the village.", "There is two mosques in the village.", "There are two mosque in the village.", "They are two mosques in the village."], "Untuk benda jamak dipakai there are, dan mosque mendapat -s. They are merujuk pada benda yang sudah dibicarakan.", "Two berarti jamak.")
fill(1, "There ___ a river near my house.", ["is", "are", "am", "be"], "A river tunggal, jadi dipakai there is.", "Perhatikan kata a.")
fill(1, "The cat is sleeping ___ the table, on the floor.", ["under", "above", "between", "into"], "Kucing ada di lantai, jadi letaknya di bawah meja.", "Kucing itu di lantai, meja ada di atasnya.")
fill(2, "The park is ___ the bank and the school.", ["between", "into", "next", "behind of"], "Between ... and ... dipakai untuk letak di antara dua tempat.", "Ada dua tempat yang disebut dengan and.")
tf(1, "\"In front of\" is the opposite of \"behind\".", True, "In front of berarti di depan, behind berarti di belakang.", "Bayangkan dua orang mengantre.")
tf(2, "\"A house beautiful\" has the correct word order.", False, "Adjective diletakkan sebelum noun: a beautiful house.", "Bandingkan dengan a big market.")
mc(2, "Someone asks, \"Where is the clinic?\" You don't know. The polite answer is ...", ["I'm sorry, I'm not from around here.", "Go away, please.", "Find it yourself.", "I know where it is, but I won't tell you."], "Kalimat itu meminta maaf dan memberi alasan dengan sopan.", "Pilih jawaban yang jujur dan ramah.")
mc(3, "\"The bakery is opposite the bank.\" You are standing in front of the bank with your back to it. The bakery is ...", ["across the street in front of you", "directly behind you, next to the bank", "inside the bank", "next door to the bank"], "Opposite berarti di seberang, jadi terlihat di depanmu ketika membelakangi bank.", "Bayangkan dua bangunan saling berhadapan.")
match(1, "Match the places with the activities.", [("hospital", "see a doctor"), ("airport", "catch a plane"), ("post office", "send a letter"), ("bakery", "buy bread")], "Setiap tempat memiliki kegiatan khasnya.", "Mulai dari tempat naik pesawat.")
match(1, "Match the opposites.", [("quiet", "noisy"), ("wide", "narrow"), ("clean", "dirty"), ("near", "far")], "Kata-kata ini berguna untuk mendeskripsikan tempat.", "Wide berarti lebar; apa lawannya?")
classify(1, "There is or there are?", {"There is": ["a bridge", "an old tree", "one shop"], "There are": ["four boats", "many children", "some houses"]}, "Benda tunggal memakai there is, sedangkan jamak memakai there are.", "Hitung bendanya: satu atau lebih?")
classify(2, "Group the words.", {"Place": ["harbor", "market", "clinic"], "Adjective": ["crowded", "narrow", "peaceful"]}, "Place adalah nama tempat; adjective menerangkan keadaan.", "Uji dengan pola: The street is ...")
fill(2, "Excuse me, how do I ___ to the station?", ["get", "arrive", "reach at", "going"], "How do I get to ...? adalah cara lazim menanyakan jalan.", "Kata ini diikuti to dan sangat umum dipakai.")

topik("food_recipe", 7, "Food and Recipes", "Turis jatuh cinta pada pisang goreng Mbah Lastri dan meminta resepnya dalam bahasa Inggris. Bantu menuliskannya!",
      "Membaca dan menulis: memahami serta menyusun resep dengan imperative, quantity, dan sequence words",
      "From Kitchen to Page", "Rasa bisa menyeberangi negara, asalkan resepnya bisa dibaca!",
      ["Resep adalah procedure text: goal, ingredients, dan steps.",
       "Langkah memakai imperative: Cut the banana. Don't burn it.",
       "Sequence words: first, next, then, after that, finally.",
       "Countable noun bisa dihitung (three eggs); uncountable noun memakai ukuran (a cup of flour).",
       "Kata kerja dapur: chop, slice, boil, fry, stir, mix, pour, add."],
      "First, peel two bananas. Then dip them in the batter. Finally, fry them until golden brown.",
      "Kamu bisa mengikuti resep dari situs luar negeri atau mengenalkan makanan Indonesia kepada dunia.",
      "Flour, rice, dan sugar tidak diberi -s untuk jumlah banyak. Pakai ukuran: two cups of rice.")
S = ("MRS. LASTRI'S FRIED BANANAS (serves 4)\nIngredients: 4 ripe bananas, 1 cup of flour, 2 tablespoons of sugar, a pinch of salt, half a cup of water, cooking oil.\n"
     "Steps: 1. Mix the flour, sugar, and salt in a bowl. 2. Pour in the water slowly and stir until smooth. 3. Peel the bananas and cut them in half. 4. Dip the bananas in the batter. "
     "5. Fry them in hot oil until golden brown. 6. Drain and serve warm. Ask an adult to help you with the hot oil.")
mc(1, "What do you do right after you add the water?", ["Stir until smooth", "Peel the bananas", "Fry the batter", "Serve it warm"], "Langkah 2: pour in the water slowly and stir until smooth.", "Baca langkah kedua sampai akhir.", S)
mc(2, "Why does the recipe mention an adult?", ["Because hot oil is dangerous", "Because bananas are expensive", "Because children dislike flour", "Because the bowl is heavy"], "Minyak panas dapat menyebabkan luka bakar.", "Bagian mana dari memasak ini yang berisiko?", S)
angka(2, "How many bananas do you need to serve 12 people?", 12, "bananas", "4/4*12", "Untuk 4 orang perlu 4 pisang, jadi untuk 12 orang perlu 12 pisang.", "Hitung dahulu pisang untuk satu orang.", S)
mc(3, "What will probably happen if you pour in all the water at once?", ["The batter may become lumpy", "The bananas will ripen", "The oil will turn cold", "The sugar will disappear forever"], "Resep meminta slowly dan until smooth; air yang dituang sekaligus mudah membuat adonan bergumpal (lumpy).", "Apa lawan dari smooth?", S)
S = ("Waiter: Good evening. Are you ready to order?\nOliver: Yes, please. I'd like grilled fish with rice.\nRuby: Is the chicken soup spicy?\nWaiter: A little bit, but we can make it mild.\n"
     "Ruby: Great! I'll have that, please. I can't eat peanuts, so please don't add any.\nWaiter: No problem. Anything to drink?\nOliver: Two glasses of iced tea, please.")
mc(1, "What does Oliver order to eat?", ["Grilled fish with rice", "Chicken soup", "Peanuts", "Fried rice with chicken"], "Oliver berkata I'd like grilled fish with rice.", "Cari ucapan I'd like.", S)
mc(2, "What does \"mild\" mean in the dialogue?", ["Not very spicy", "Very cold", "Extra salty", "Not fully cooked"], "Pelayan menawarkan membuat sup yang agak pedas menjadi mild, yaitu tidak terlalu pedas.", "Kata ini dipertentangkan dengan spicy.", S)
mc(3, "Why does Ruby mention peanuts?", ["To avoid food that she can't eat", "To order more peanuts", "To complain about the price of the food", "To ask how to cook them"], "Ia tidak bisa makan kacang, sehingga meminta agar tidak ditambahkan.", "Perhatikan can't dan don't add.", S)
S = ("SUKAJATI FOOD STALL\nItem | Price\nFried rice | Rp15,000\nVegetable soup | Rp10,000\nGrilled corn | Rp7,000\nIced tea | Rp4,000\nSpecial: Buy two fried rice, get one iced tea free!")
mc(1, "Which food is the cheapest?", ["Grilled corn", "Fried rice", "Vegetable soup", "Fried chicken"], "Di antara makanan, grilled corn berharga Rp7,000; iced tea adalah minuman.", "Food berarti makanan, bukan minuman.", S)
angka(2, "You buy one vegetable soup and two grilled corn. How much do you pay (in rupiah)?", 24000, "rupiah", "10000+2*7000", "10.000 + 2 × 7.000 = 24.000 rupiah.", "Hitung dahulu harga dua jagung.", S)
tf(2, "If you buy two fried rice, you must pay for the iced tea.", False, "Promonya menyebut get one iced tea free, artinya satu es teh gratis.", "Apa arti free?", S)
mc(1, "Which verb means \"memotong tipis-tipis\"?", ["slice", "boil", "pour", "stir"], "Slice berarti mengiris; boil merebus, pour menuang, dan stir mengaduk.", "Bayangkan roti tawar: a ... of bread.")
fill(1, "___ the eggs in hot water for ten minutes.", ["Boil", "Slice", "Fry", "Peel"], "Merebus di dalam air panas memakai kata boil.", "Alatnya panci berisi air, bukan minyak.")
fill(2, "How ___ sugar do we need?", ["much", "many", "lot", "any"], "Sugar adalah uncountable noun, jadi dipakai how much.", "Bisakah kamu menghitung satu gula, dua gula?")
fill(2, "Wash the vegetables. ___, chop them into small pieces.", ["Then", "Because", "But", "Or"], "Then menandai langkah berikutnya.", "Kamu butuh sequence word.")
fill(1, "I'd like a ___ of milk, please.", ["glass", "slice", "loaf", "plate"], "Susu adalah minuman yang disajikan dalam gelas.", "Pilih wadah untuk minuman.")
tf(1, "\"Don't add too much salt\" is a negative imperative.", True, "Larangan memakai don't diikuti kata kerja dasar.", "Kalimat ini menyuruh untuk tidak melakukan sesuatu.")
tf(2, "\"Rice\" is a countable noun, so we say \"two rices\" for two plates of rice.", False, "Rice tidak dihitung satuan; gunakan two plates of rice.", "Pakai wadah atau ukuran untuk menghitungnya.")
mc(2, "Choose the correct sentence.", ["There is some water in the glass.", "There are some water in the glass.", "There is some waters in the glass.", "There are a water in the glass."], "Water uncountable, sehingga memakai there is dan tanpa -s.", "Water diperlakukan seperti benda tunggal.")
mc(3, "Which instruction is the clearest for a beginner?", ["Bake the cake for 30 minutes at 180°C.", "Bake the cake until you feel it's okay.", "Bake the cake for a while.", "Bake the cake somewhere hot."], "Waktu dan suhu yang pasti memudahkan pemula mengikuti langkah.", "Cari langkah yang memuat ukuran.")
match(1, "Match the taste with the food.", [("sweet", "honey"), ("sour", "lime"), ("salty", "seawater"), ("spicy", "chili")], "Madu manis, jeruk nipis asam, air laut asin, dan cabai pedas.", "Mulai dari rasa cabai.")
match(2, "Match the quantity with the noun.", [("a loaf of", "bread"), ("a bar of", "chocolate"), ("a cup of", "coffee"), ("a bunch of", "grapes")], "Setiap ungkapan jumlah punya pasangan lazimnya.", "Bunch berarti tandan atau ikat.")
classify(1, "Countable or uncountable?", {"Countable": ["egg", "carrot", "banana"], "Uncountable": ["flour", "oil", "sugar"]}, "Telur bisa dihitung satu per satu, sedangkan tepung dan minyak perlu diukur.", "Coba ucapkan: one ..., two ...")
urut(1, "Put the steps for making iced tea in order.", ["Boil some water.", "Put a tea bag in a cup and pour in the hot water.", "Take the tea bag out after three minutes.", "With the tea bag out, stir in some sugar.", "Add ice cubes to the sweet tea and serve."], "Air direbus, teh diseduh, kantong diangkat, gula diaduk, lalu es ditambahkan pada teh manis.", "Es ditambahkan paling akhir agar tidak mencair karena air panas.")
urut(2, "Arrange the words into a sentence.", ["Mix", "the flour", "with warm water", "in a bowl."], "Kalimatnya: Mix the flour with warm water in a bowl.", "Resep dimulai dengan kata kerja perintah.")

# ================================================================ KELAS 8
topik("past_events", 8, "Past Events", "Buku harian penjaga mercusuar menyimpan kisah malam badai. Baca catatannya untuk tahu mengapa lampu padam!",
      "Membaca dan menulis: memahami serta menyusun recount text dengan simple past dan time connectives",
      "Yesterday's Story", "Setiap orang punya cerita tentang kemarin. Mari belajar menceritakannya!",
      ["Simple past dipakai untuk kejadian yang sudah selesai: We visited the lighthouse yesterday.",
       "Regular verbs mendapat -ed: walk–walked. Irregular verbs berubah bentuk: go–went, see–saw, buy–bought.",
       "Negatif dan tanya memakai did, lalu kata kerja dasar: I didn't go. Did you go?",
       "Was untuk I/he/she/it; were untuk you/we/they.",
       "Recount text: orientation (siapa, kapan, di mana), events (urutan kejadian), re-orientation (penutup atau kesan)."],
      "Last Sunday, we went to Teluk Biru. First, we swam. After that, we ate grilled fish. It was a wonderful day.",
      "Gunakan recount untuk menulis buku harian, laporan perjalanan, atau cerita liburan.",
      "Setelah did, kata kerja tidak ikut berubah: Did you see it? Bukan Did you saw it?")
S = ("Friday, 9 January. A terrible storm hit the bay last night. At eight o'clock, I heard a loud crack. Lightning struck the power line, and the lighthouse went dark. "
     "Two fishing boats were still at sea! I ran to the storeroom, found an old oil lamp, and carried it up 120 steps. I waved it for three hours. "
     "Both boats arrived safely at eleven. My arms hurt this morning, but I am smiling.")
mc(1, "What made the lighthouse go dark?", ["Lightning struck the power line", "The keeper fell asleep", "A fishing boat hit the lighthouse", "The oil lamp broke"], "Teks: Lightning struck the power line, and the lighthouse went dark.", "Cari penyebab sebelum went dark.", S)
mc(2, "Why did the keeper wave the oil lamp?", ["To guide the boats home", "To warm his arms", "To find the storeroom", "To scare the birds"], "Dua perahu masih di laut dan membutuhkan cahaya sebagai penunjuk arah.", "Siapa yang membutuhkan cahaya malam itu?", S)
urut(2, "Put the events in order.", ["The keeper heard a loud crack.", "The lighthouse went dark.", "He ran to the storeroom and found a lamp.", "He carried the lamp up the steps.", "Both boats arrived safely."], "Urutannya mengikuti catatan harian dari bunyi keras sampai perahu tiba.", "Ikuti keterangan waktu dari pukul delapan sampai sebelas.", S)
mc(3, "Why is the keeper smiling although his arms hurt?", ["He is glad that everyone is safe", "He won a prize for climbing", "He does not like fishing boats", "He is going to repair the lamp"], "Kedua perahu tiba dengan selamat, sehingga usahanya tidak sia-sia.", "Lihat apa yang terjadi pada pukul sebelas.", S)
S = ("Last holiday, my class went camping by the river. We arrived in the afternoon and put up our tents. Bima said he didn't need any help. "
     "Ten minutes later, his tent fell down with him inside it! Everybody laughed, even Bima. In the evening, we cooked noodles and told stories. "
     "Suddenly, it rained heavily, so we all slept in the school bus. It wasn't the trip we planned, but it was the best one.")
mc(1, "When did they arrive at the camp?", ["In the afternoon", "In the morning", "At midnight", "In the evening"], "Teks: We arrived in the afternoon.", "Cari kata arrived.", S)
mc(2, "Why did they sleep in the bus?", ["It rained heavily", "They lost their tents", "The bus was new", "Bima asked them to"], "Kata so menunjukkan akibat dari hujan lebat.", "Cari kata sebelum so.", S)
tf(2, "Bima was angry when his tent fell down.", False, "Teks: Everybody laughed, even Bima. Ia ikut tertawa.", "Apa yang dilakukan Bima setelah tendanya roboh?", S)
mc(3, "What does the last sentence tell us about the writer?", ["The writer enjoyed the unexpected trip", "The writer wants the money back", "The writer had planned for the heavy rain", "The writer never went camping"], "Perjalanan tidak sesuai rencana, tetapi justru menjadi yang terbaik.", "Perhatikan bagian setelah kata but.", S)
S = ("Naya: Where were you yesterday? I called you twice.\nRaka: Sorry! I was at my grandmother's house. I didn't bring my phone.\nNaya: What did you do there?\n"
     "Raka: I fixed her radio. It took all day, but it finally worked. Then she gave me a whole jar of cookies.\nNaya: Did you bring any for us?\nRaka: Well... I ate the last one this morning.")
mc(1, "Where was Raka yesterday?", ["At his grandmother's house", "At Naya's house", "At a radio station in the city", "At school"], "Raka berkata I was at my grandmother's house.", "Cari jawaban setelah kata Sorry.", S)
mc(2, "Why didn't Raka answer the calls?", ["He didn't bring his phone", "He was angry with Naya", "His phone was new", "He was eating cookies"], "Ia mengatakan tidak membawa ponselnya.", "Cari kalimat negatif yang diucapkan Raka.", S)
mc(1, "The past form of \"go\" is ...", ["went", "goed", "gone", "going"], "Go adalah irregular verb; bentuk past-nya went, sedangkan gone adalah past participle.", "Kata ini tidak memakai -ed.")
mc(2, "Choose the correct question.", ["Did you see the parade?", "Did you saw the parade?", "Do you saw the parade?", "Were you see the parade?"], "Setelah did, kata kerja kembali ke bentuk dasar.", "Hanya satu kata yang perlu menunjukkan waktu lampau.")
fill(1, "They ___ at the beach last Sunday.", ["were", "was", "are", "is"], "They berpasangan dengan were pada waktu lampau.", "Last Sunday menandakan waktu lampau, dan they jamak.")
fill(2, "I ___ a small shell and gave it to my sister.", ["found", "find", "finded", "finding"], "Find berubah menjadi found, sejajar dengan gave.", "Kata kerjanya harus sama-sama bentuk lampau seperti gave.")
fill(2, "She didn't ___ the bus this morning.", ["catch", "caught", "catches", "catching"], "Setelah didn't dipakai kata kerja dasar.", "Penanda lampau sudah ada pada didn't.")
tf(1, "\"Yesterday\" is a time signal for the simple past.", True, "Yesterday berarti kemarin, sehingga kejadiannya sudah lewat.", "Apakah kemarin sudah selesai?")
tf(2, "The past form of \"buy\" is \"buyed\".", False, "Buy adalah irregular verb dengan bentuk past bought.", "Kata ini berubah seperti bring–brought.")
mc(3, "Which sentence best fits the re-orientation of a recount text?", ["It was tiring, but I would love to do it again.", "Last week, my family went to a small island.", "First, we rented a wooden boat.", "After that, we looked for a place to eat."], "Re-orientation berisi kesan penulis di akhir cerita.", "Cari kalimat yang berisi kesan.")
match(1, "Match the verbs with their past forms.", [("see", "saw"), ("take", "took"), ("write", "wrote"), ("swim", "swam")], "Semuanya irregular verbs, jadi bentuknya perlu diingat.", "Ucapkan pasangannya; bunyi vokalnya berubah.")
match(2, "Match the parts of a recount with the examples.", [("Orientation", "Last May, we visited an old fort."), ("Event 1", "First, a guide showed us the main gate."), ("Event 2", "Then we climbed the tower."), ("Re-orientation", "I learned a lot that day.")], "Orientation mengenalkan waktu dan tempat; re-orientation menutup dengan kesan.", "First dan Then menandai urutan kejadian.")
classify(1, "Regular or irregular?", {"Regular": ["visit", "clean", "watch"], "Irregular": ["eat", "come", "drink"]}, "Visited, cleaned, watched memakai -ed; ate, came, drank berubah bentuk.", "Coba tambahkan -ed dan dengarkan apakah wajar.")
classify(2, "Was or were?", {"was": ["I ... tired", "The sea ... calm"], "were": ["We ... late", "The waves ... high", "You ... right"]}, "Was untuk I dan subjek tunggal; were untuk you dan subjek jamak.", "Tentukan dahulu subjeknya tunggal atau jamak.")
urut(2, "Arrange the words into a sentence.", ["We", "didn't", "go", "to the beach", "because", "it rained."], "Kalimatnya: We didn't go to the beach because it rained.", "Alasannya diletakkan setelah because.")
fill(3, "While we were walking home, we ___ a strange sound.", ["heard", "hear", "were heard", "hearing"], "Kejadian singkat yang menyela dipakai simple past: heard.", "Suara itu muncul tiba-tiba saat kegiatan lain sedang berlangsung.")

topik("comparing", 8, "Comparing Things", "Dina harus memilih perahu untuk memandu tamu. Bandingkan ukuran, kecepatan, dan harganya!",
      "Membaca dan berbicara: membandingkan orang, benda, dan tempat dengan as...as, comparative, dan superlative",
      "Bigger, Better, Best", "Mana yang lebih cepat? Mana yang paling murah? Membandingkan membantu kita memilih.",
      ["Comparative membandingkan dua hal: small–smaller than; expensive–more expensive than.",
       "Superlative membandingkan tiga atau lebih: the smallest, the most expensive.",
       "As ... as menyatakan kesamaan: Dina is as tall as Naya.",
       "Bentuk khusus: good–better–best, bad–worse–worst, far–farther/further–farthest/furthest.",
       "Kata berakhiran konsonan + y berubah menjadi -ier: easy–easier–easiest."],
      "The red boat is cheaper than the blue boat, but the blue boat is the fastest of all.",
      "Kamu membandingkan harga, rute, dan ukuran hampir setiap hari saat berbelanja atau bepergian.",
      "Jangan memakai dua penanda sekaligus. More bigger salah; yang benar bigger.")
S = ("Boat | Length | Top speed | Rent per hour\nCamar | 6 m | 20 km/h | Rp60,000\nLumba | 8 m | 35 km/h | Rp110,000\nPenyu | 10 m | 15 km/h | Rp90,000")
mc(1, "Which boat is the fastest?", ["Lumba", "Camar", "Penyu", "Camar and Penyu"], "Lumba mencapai 35 km/h, tertinggi dalam tabel.", "Bandingkan kolom Top speed.", S)
mc(2, "Which statement is true?", ["Penyu is longer than Lumba.", "Camar is more expensive than Penyu.", "Lumba is the slowest boat.", "Penyu is as long as Camar."], "Penyu 10 m dan Lumba 8 m, jadi Penyu lebih panjang.", "Periksa kolom Length satu per satu.", S)
angka(2, "How much more per hour does Lumba cost than Camar (in rupiah)?", 50000, "rupiah", "110000-60000", "110.000 − 60.000 = 50.000 rupiah.", "Kurangkan kedua harga sewa.", S)
mc(3, "A family wants a long boat and is not in a hurry, but Lumba is too expensive for them. What should they rent?", ["Penyu, because it is the longest and cheaper than Lumba", "Lumba, because it is the fastest and the longest of them all", "Camar, because it is the longest boat", "Lumba, because it is cheaper than Penyu"], "Penyu terpanjang, dan harganya Rp90,000, di bawah Lumba.", "Cocokkan dua syarat: panjang dan harga.", S)
S = ("Naya and Dina are best friends, but they are quite different. Naya is 152 cm tall, and Dina is 158 cm. Naya is quieter than Dina, and she reads more books. Dina swims better than anyone in her class. "
     "They both think science is more interesting than history. However, Dina says math is the most difficult subject, while Naya says it is as easy as drawing.")
mc(1, "Who is taller?", ["Dina", "Naya", "They are the same height", "The text doesn't say"], "Dina 158 cm, sedangkan Naya 152 cm.", "Bandingkan dua angka tingginya.", S)
mc(2, "Which subject do both girls like more than history?", ["Science", "Math", "Drawing", "Swimming"], "Teks: They both think science is more interesting than history.", "Cari kata both.", S)
mc(3, "What does Naya think about math?", ["It is easy for her", "It is harder than history", "It is the most difficult subject", "It is boring"], "Ia berkata math is as easy as drawing, jadi baginya mudah.", "Cari as ... as pada kalimat terakhir.", S)
tf(2, "Dina is the best swimmer in her class.", True, "Swims better than anyone in her class berarti paling baik di kelas.", "Apa arti better than anyone?", S)
S = ("Tourist: Which way is better to the island, by ferry or by speedboat?\nDina: The ferry is cheaper and safer in big waves. The speedboat is much faster, but it is also noisier.\n"
     "Tourist: I get seasick easily, and I have plenty of time.\nDina: Then I think the ferry is the best choice for you. It's less bumpy, too.")
mc(1, "According to Dina, which one is faster?", ["The speedboat", "The ferry", "The island", "Both are the same"], "Dina berkata The speedboat is much faster.", "Cari kata faster.", S)
mc(2, "Why does Dina recommend the ferry?", ["The tourist gets seasick and isn't in a hurry", "The tourist wants to arrive very quickly", "The speedboat is not working today", "The ferry is noisier than the speedboat"], "Ferry lebih stabil, dan turis punya banyak waktu.", "Baca dua hal yang dikatakan turis tentang dirinya.", S)
mc(1, "The comparative form of \"big\" is ...", ["bigger", "biger", "more big", "biggest"], "Huruf g digandakan karena kata berpola konsonan-vokal-konsonan.", "Huruf terakhirnya digandakan.")
mc(2, "Choose the correct sentence.", ["This bag is more expensive than that one.", "This bag is expensiver than that one.", "This bag is most expensive than that one.", "This bag is more expensive that one."], "Kata panjang memakai more ... than.", "Expensive terdiri atas tiga suku kata.")
fill(1, "A whale is ___ than a dolphin.", ["larger", "largest", "large", "the largest"], "Membandingkan dua hewan dengan than memakai comparative.", "Kata than adalah petunjuknya.")
fill(2, "This is the ___ day of my life! I won the contest.", ["happiest", "happier", "happy", "most happy than"], "The ... of my life memakai superlative, dan y berubah menjadi i.", "Perhatikan kata the dan of my life.")
fill(2, "My old phone is not as good ___ my new one.", ["as", "than", "like", "from"], "Pola kesetaraan dan ketidaksetaraan memakai as ... as.", "Pasangan kata sebelum good harus diulang.")
fill(3, "The weather today is ___ than yesterday; we can't even open the door.", ["worse", "bad", "worst", "badder"], "Bad memiliki comparative khusus, yaitu worse.", "Kata ini irregular, seperti good–better.")
tf(1, "\"The tallest\" is used to compare three or more things.", True, "Superlative menunjukkan yang paling di antara tiga atau lebih.", "Bandingkan dengan taller than yang hanya untuk dua.")
tf(2, "\"More faster\" is correct because it uses two comparisons.", False, "Cukup faster; more tidak dipakai bersama -er.", "Satu penanda sudah cukup.")
match(1, "Match the adjectives with the superlatives.", [("good", "the best"), ("easy", "the easiest"), ("beautiful", "the most beautiful"), ("hot", "the hottest")], "Kata pendek memakai -est, kata panjang the most, dan good berubah khusus.", "Mulai dari kata yang paling panjang.")
match(2, "Match the sentences with the same meaning.", [("Budi is taller than Ali.", "Ali is shorter than Budi."), ("Tea is cheaper than coffee.", "Coffee is more expensive than tea."), ("The bus is slower than the train.", "The train is faster than the bus."), ("A is as heavy as B.", "A and B weigh the same.")], "Membalik subjek harus diikuti lawan kata sifatnya.", "Cari kalimat dengan dua nama yang sama.")
classify(2, "How do we make the comparative?", {"Add -er / -ier": ["short", "clean", "busy"], "Use more": ["careful", "important", "famous"]}, "Kata pendek dan kata berakhiran -y memakai -er/-ier; kata lain yang lebih panjang memakai more.", "Hitung suku katanya.")
urut(2, "Arrange the words into a sentence.", ["The blue whale", "is", "the largest", "animal", "in the world."], "Kalimatnya: The blue whale is the largest animal in the world.", "Superlative diletakkan sebelum noun.")
urut(1, "Arrange from the smallest to the largest.", ["an ant", "a mouse", "a goat", "a buffalo", "a whale"], "Ukurannya naik dari semut, tikus, kambing, kerbau, sampai paus.", "Mulai dari serangga.")

topik("invitations", 8, "Invitations", "Festival Teluk Biru butuh tamu! Tulis undangan yang jelas, dan baca balasan yang datang.",
      "Membaca, berbicara, dan menulis: membuat, menerima, dan menolak undangan dengan sopan serta memahami detail acara",
      "You're Invited!", "Undangan yang baik membuat orang tersenyum dan tahu persis harus datang ke mana.",
      ["Undangan memuat acara, hari dan tanggal, waktu, tempat, serta cara membalas (RSVP).",
       "Mengajak: Would you like to come? Let's go! How about joining us?",
       "Menerima: I'd love to. That sounds great!",
       "Menolak dengan sopan: I'd love to, but I have to help my mother.",
       "Would you like diikuti to + verb; how about diikuti verb-ing."],
      "Would you like to watch the boat race on Saturday? — I'd love to, but I have a test. Maybe next time!",
      "Ungkapan ini berguna untuk ulang tahun, kerja kelompok, dan kegiatan sekolah.",
      "I'd love to, but ... sebenarnya penolakan sopan. Dengarkan kalimat sampai selesai!")
S = ("TELUK BIRU SEA FESTIVAL\nDear Class 8 students,\nYou are invited to our beach clean-up and kite show!\nDay/Date: Saturday, 18 July\nTime: 7:00–11:00 a.m.\nPlace: East Beach, near the lighthouse\n"
     "Please bring: gloves, a hat, and your own water bottle\nLunch is provided.\nRSVP by 15 July to Dina.")
mc(1, "Where will the event take place?", ["At East Beach", "At the school hall", "In Dina's house", "Inside the lighthouse"], "Baris Place menyebut East Beach, near the lighthouse.", "Cari baris Place.", S)
mc(2, "What do students NOT need to bring?", ["Lunch", "Gloves", "A hat", "A water bottle"], "Teks menyebut Lunch is provided, artinya makan siang disediakan.", "Apa arti provided?", S)
angka(1, "How many hours does the event last?", 4, "hours", "11-7", "Dari 7:00 sampai 11:00 adalah 4 jam.", "Hitung selisih waktu mulai dan selesai.", S)
mc(3, "Raka reads the invitation on 16 July. What is the problem?", ["The deadline to reply has passed", "The event has already finished", "The place is not mentioned", "The kite show is cancelled"], "RSVP by 15 July berarti balasan paling lambat 15 Juli.", "Bandingkan tanggal itu dengan baris RSVP.", S)
S = ("Bima: Hey, Naya! Would you like to go fishing with us this Sunday?\nNaya: That sounds fun! What time?\nBima: We're leaving at five in the morning.\n"
     "Naya: Oh no. I'd love to, but I have to take my brother to the clinic at six.\nBima: No worries. How about joining us for lunch after that? We'll grill the fish.\nNaya: Perfect! I'll bring some chili sauce.")
mc(1, "What does Bima invite Naya to do first?", ["Go fishing", "Cook sauce", "Visit a clinic", "Grill chicken"], "Bima bertanya Would you like to go fishing with us?", "Baca ajakan pertama.", S)
mc(2, "Why can't Naya join the fishing trip?", ["She has to take her brother to the clinic", "She doesn't like fish at all", "She has no fishing tools", "She always wakes up late on Sunday mornings"], "Alasannya diucapkan setelah I'd love to, but.", "Cari kata but.", S)
tf(2, "In the end, Naya will join Bima for lunch.", True, "Naya menjawab Perfect! dan akan membawa saus cabai.", "Apa balasan Naya atas ajakan kedua?", S)
mc(3, "What makes Naya's refusal polite?", ["She shows interest and gives a reason", "She changes the topic quickly", "She answers with only one word", "She asks Bima to cancel the trip"], "I'd love to menunjukkan minat, lalu alasan membuat Bima mengerti.", "Ada dua bagian dalam penolakannya.", S)
S = ("Hi Mei,\nThank you for inviting me to your birthday party. I'm so sorry, but I can't come because we will be at my cousin's wedding that day. "
     "I have a small present for you, and I'd like to give it to you on Monday. Have a wonderful party, and please save me a slice of cake!\nYour friend,\nDamar")
mc(1, "Why did Damar write the message?", ["To decline an invitation", "To ask for a present", "To invite Mei to a wedding", "To sell a cake"], "Ia berterima kasih lalu berkata I can't come.", "Decline berarti menolak. Apa keputusan Damar?", S)
mc(2, "When will Damar give the present?", ["On Monday", "At the party", "At the wedding", "Next month"], "Teks: I'd like to give it to you on Monday.", "Cari nama hari.", S)
mc(1, "Which expression is an invitation?", ["Would you like to come to my house?", "I came to your house yesterday.", "Where is your house?", "Your house is very big."], "Would you like to ...? adalah pola mengajak dengan sopan.", "Cari kalimat yang mengajak.")
mc(1, "A: \"Let's play badminton!\" B: \"...\" (B agrees)", ["Good idea! Let's go.", "Sorry, I'm busy today.", "I don't think so.", "No, thank you."], "Good idea menunjukkan persetujuan.", "Agree berarti setuju.")
fill(1, "Would you like to ___ us for dinner?", ["join", "joining", "joined", "joins"], "Setelah would you like to dipakai kata kerja dasar.", "Kata to diikuti bentuk dasar.")
fill(2, "How about ___ a movie tonight?", ["watching", "watch", "to watch", "watched"], "How about diikuti verb-ing.", "Setelah about dipakai bentuk yang berfungsi sebagai kata benda.")
fill(2, "I'd love to come, ___ I have a piano lesson.", ["but", "so", "because", "or"], "But menghubungkan keinginan dengan halangan.", "Kedua bagian kalimat itu berlawanan.")
tf(1, "\"RSVP\" on an invitation asks guests to reply.", True, "RSVP meminta tamu memberi tahu apakah mereka akan hadir.", "Panitia perlu tahu jumlah tamu.")
tf(2, "\"I'd love to, but I can't\" means the speaker will come.", False, "Bagian but I can't menunjukkan bahwa ia tidak bisa datang.", "Jangan berhenti mendengarkan sebelum kata but.")
mc(3, "Which invitation gives enough information?", ["Come to our chess club at Room 5 on Tuesday, 3 p.m.", "Come to our chess club soon, it will be a lot of fun!", "Our chess club is the best, see you there!", "Chess club on Tuesday, you know where."], "Hanya kalimat itu yang memuat tempat, hari, dan jam sekaligus.", "Periksa: where, day, dan time.")
mc(2, "Which is the most polite way to refuse an invitation from your teacher?", ["I'm sorry, Sir. I have a family event that day.", "No way, Sir. That sounds like a boring event.", "Not interested, Sir.", "Ask someone else."], "Kalimat itu memuat permintaan maaf dan alasan.", "Pilih yang memuat sorry dan alasan.")
match(1, "Match the invitation parts with the details.", [("Event", "Kite Show"), ("Date", "18 July"), ("Time", "7 a.m."), ("Place", "East Beach")], "Event adalah acara, date tanggal, time waktu, dan place tempat.", "Mulai dari yang memuat nama bulan.")
match(2, "Match the expressions with their functions.", [("Let's have lunch together.", "inviting"), ("I'd be happy to!", "accepting"), ("I'm afraid I can't.", "declining"), ("Thanks for having me.", "thanking the host")], "I'm afraid I can't adalah cara halus untuk menolak, bukan berarti takut.", "I'm afraid di sini bukan soal rasa takut.")
classify(1, "Accepting or declining?", {"Accepting": ["Sure, I'd love to.", "Sounds great!", "Count me in!"], "Declining": ["Maybe next time.", "Sorry, I can't make it.", "I wish I could, but I'm busy."]}, "Count me in berarti ikutkan saya; can't make it berarti tidak bisa hadir.", "Apakah orang itu akan datang?")
urut(1, "Arrange the words into a sentence.", ["Would", "you", "like", "to come", "to my party?"], "Kalimatnya: Would you like to come to my party?", "Kalimat tanya ini dimulai dengan would.")
urut(3, "Put the dialogue in order.", ["Are you free on Saturday?", "Yes, I am. Why do you ask?", "We're having a picnic. Would you like to come?", "I'd love to! What should I bring?", "Just bring some fruit. See you there!"], "Percakapan dimulai dengan menanyakan waktu luang, mengajak, menerima, lalu memberi detail.", "Setiap jawaban harus cocok dengan pertanyaan sebelumnya.")

topik("asking_help", 8, "Asking for Help", "Tas seorang turis hilang di dermaga. Dengarkan baik-baik, tawarkan bantuan, dan jelaskan langkahnya!",
      "Menyimak–berbicara: meminta, menawarkan, menerima, dan menolak bantuan dengan sopan dalam situasi nyata",
      "Could You Help Me?", "Meminta tolong bukan tanda lemah. Justru orang yang berani bertanya lebih cepat menemukan jalan.",
      ["Meminta tolong: Can you help me? Could you ..., please? Would you mind ...-ing?",
       "Could dan would terdengar lebih sopan daripada can.",
       "Menawarkan bantuan: Can I help you? Do you need a hand? Let me carry it.",
       "Menerima: Yes, please. Thank you. Menolak: No, thanks. I'm fine.",
       "Would you mind dijawab Not at all bila kita bersedia menolong."],
      "Could you open the window, please? — Sure, no problem.",
      "Ungkapan ini penting saat tersesat, berbelanja, atau menghadapi keadaan darurat.",
      "Would you mind helping me? dijawab Not at all bila mau. Jawaban Yes, I would mind justru berarti keberatan.")
S = ("Tourist: Excuse me, could you help me? I can't find my backpack.\nDina: Of course. What does it look like?\nTourist: It's dark blue with a yellow star on the front. My passport is inside!\n"
     "Dina: Don't worry. Where did you last see it?\nTourist: At the snack stall, I think.\nDina: Let's check there first. If we can't find it, we'll report it to the harbor office.")
mc(1, "What has the tourist lost?", ["A backpack", "A yellow star", "A snack", "A boat ticket"], "Turis berkata I can't find my backpack.", "Cari kalimat dengan can't find.", S)
mc(2, "Why is the tourist especially worried?", ["The passport is in the bag", "The bag is very expensive", "The snack stall is closed", "The office is far away"], "Paspor sangat penting bagi orang yang bepergian ke luar negeri.", "Baca kalimat dengan tanda seru.", S)
mc(2, "What will they do first?", ["Check the snack stall", "Go to the harbor office", "Buy a new backpack", "Call the police"], "Dina berkata Let's check there first; there merujuk pada snack stall.", "Kata there merujuk ke tempat pada kalimat sebelumnya.", S)
mc(3, "Which extra question would help Dina the most?", ["When did you last have it?", "Do you like the color blue?", "Is your passport photo nice?", "Do you eat snacks every day?"], "Waktu terakhir tas terlihat mempersempit pencarian.", "Informasi apa yang membantu menelusuri kejadian?", S)
S = ("NOTICE\nNeed help at the library?\n- To borrow a book: go to Desk 1\n- To use a computer: ask at Desk 2\n- Lost something? See Mr. Hadi in Room 4\n- Emergency: press the red button near the door\nPlease speak softly. We are happy to help!")
mc(1, "Where should you go if you lose your pencil case?", ["Room 4", "Desk 1", "Desk 2", "The red button"], "Lost something? See Mr. Hadi in Room 4.", "Cari kata lost.", S)
mc(2, "When should you press the red button?", ["When there is an emergency", "When you want a book", "When the room is quiet", "When a computer is free"], "Tombol merah hanya untuk keadaan darurat.", "Cari baris yang memuat red button.", S)
tf(1, "Visitors can speak loudly in the library.", False, "Pengumuman meminta please speak softly, yaitu berbicara pelan.", "Apa arti softly?", S)
S = ("Raka: These boxes are so heavy!\nMei: Do you need a hand?\nRaka: Yes, please! Could you take the small one?\nMei: Sure. Where should I put it?\nRaka: On the table, please. Be careful, there are glasses inside.\n"
     "Mei: Got it. Would you like me to carry this one, too?\nRaka: No, thanks. I can manage. You've been a big help!")
mc(1, "What does \"Do you need a hand?\" mean?", ["Do you need help?", "Do you have two hands?", "Is your hand hurt?", "Can I shake your hand?"], "A hand dalam ungkapan ini berarti bantuan.", "Ungkapan ini tidak dimaknai kata per kata.", S)
mc(2, "Why should Mei be careful?", ["The box has glasses in it", "The table is broken", "The floor is wet", "The box is too big for her"], "Raka berkata there are glasses inside, dan gelas mudah pecah.", "Baca kalimat setelah Be careful.", S)
mc(2, "\"I can manage\" means ...", ["I can do it by myself", "I am a manager", "I need more help with this", "I don't like it"], "Raka menolak bantuan berikutnya karena ia sanggup sendiri.", "Ia mengatakannya setelah No, thanks.", S)
mc(1, "Which one is a request for help?", ["Could you show me the way, please?", "I can swim very well without any help.", "This is my new umbrella.", "He helped me yesterday."], "Could you ..., please? adalah pola meminta bantuan.", "Cari kalimat dengan please.")
mc(2, "Which request is the most polite?", ["Could you pass me the salt, please?", "Pass the salt.", "Salt!", "Give me the salt now because I need it."], "Could dan please membuat permintaan terdengar sopan.", "Cari kalimat dengan dua penanda kesopanan.")
fill(1, "Can you ___ me with this math problem?", ["help", "helps", "helping", "helped"], "Setelah can dipakai kata kerja dasar.", "Can adalah modal verb.")
fill(2, "Would you mind ___ the door?", ["closing", "close", "to close", "closed"], "Would you mind diikuti verb-ing.", "Setelah mind, kata kerjanya mendapat akhiran.")
fill(1, "___ I help you with those bags?", ["Can", "Am", "Do", "Did"], "Can I help you ...? adalah cara menawarkan bantuan.", "Kata ini menunjukkan kemampuan atau tawaran.")
tf(1, "\"Yes, please\" is used to accept an offer.", True, "Yes, please berarti ya, saya mau.", "Bandingkan dengan No, thanks.")
tf(3, "A: \"Would you mind helping me?\" B: \"Not at all.\" This means B will help.", True, "Mind berarti keberatan; Not at all berarti sama sekali tidak keberatan.", "Artikan dahulu kata mind.")
mc(3, "Your friend looks stressed about homework but says, \"I'm fine.\" What is the best thing to say?", ["Okay, but I'm here if you need any help.", "You are not fine. Give me your book.", "Then stop looking so sad, please.", "Good, because I don't want to help you."], "Kalimat itu menghargai jawabannya sekaligus tetap menawarkan dukungan.", "Pilih yang tidak memaksa, tetapi tetap peduli.")
mc(3, "You need directions, but the person speaks too fast. You say ...", ["Sorry, could you speak more slowly, please?", "Sorry, could you speak faster, please?", "Never talk to me like that, please.", "Thank you, I speak very slowly."], "Meminta orang berbicara lebih pelan dengan sopan membantu kita memahami.", "Slowly adalah lawan dari fast.")
match(1, "Match the problems with the offers.", [("I'm thirsty.", "Shall I get you some water?"), ("It's so dark here.", "Let me turn on the light."), ("I don't understand this lesson.", "Would you like me to explain it?"), ("This bag is heavy.", "Let me carry it for you.")], "Setiap tawaran menyelesaikan masalah yang disebutkan.", "Turn on the light berarti menyalakan lampu.")
match(2, "Match the expressions with the replies.", [("Thank you so much.", "You're welcome."), ("Can I help you?", "Yes, please. I'm looking for a map."), ("Could you hold this?", "Sure, no problem."), ("Sorry to bother you.", "It's okay. What do you need?")], "Balasan harus sesuai dengan fungsi ungkapannya.", "Mulai dari balasan atas ucapan terima kasih.")
classify(1, "Asking for help or offering help?", {"Asking for help": ["Could you lend me a pen?", "Can you carry this, please?", "I need your help."], "Offering help": ["Do you need a hand?", "Shall I open the door?", "Let me help you."]}, "Asking berarti pembicara membutuhkan bantuan; offering berarti pembicara memberi bantuan.", "Siapa yang akan ditolong: pembicara atau pendengar?")
urut(2, "Arrange the words into a sentence.", ["Could", "you", "tell me", "where", "the station", "is?"], "Kalimatnya: Could you tell me where the station is? Pada pertanyaan tak langsung, is berada di akhir.", "Dalam pertanyaan tak langsung, kata kerja be berada di akhir.")
urut(2, "Put the dialogue in order.", ["Excuse me, could you help me?", "Sure. What's the matter?", "My bike has a flat tire.", "There is a repair shop near the harbor.", "Thank you for telling me about the shop!"], "Dimulai dengan meminta tolong, menjelaskan masalah, mendapat saran, lalu berterima kasih.", "Masalah dijelaskan setelah ditanya.")

B.lanjut("comparing")
classify(1, "Comparative or superlative?", {"Comparative": ["heavier", "more useful", "thinner"], "Superlative": ["the heaviest", "the most useful", "the thinnest"]}, "Comparative memakai -er atau more; superlative memakai the ... -est atau the most.", "Perhatikan kata the dan akhiran katanya.")

# ================================================================ KELAS 9
topik("procedures_en", 9, "Procedure Texts", "Alat pendeteksi hemat energi datang dengan buku petunjuk berbahasa Inggris. Pasang dengan benar sebelum pameran!",
      "Membaca dan menulis: memahami manual dan tips serta menyusun procedure text yang jelas dan aman",
      "Read the Manual!", "Banyak barang rusak bukan karena murahan, tetapi karena petunjuknya tidak dibaca.",
      ["Procedure text menjelaskan cara melakukan, memakai, atau membuat sesuatu.",
       "Strukturnya: goal, materials/tools, dan steps.",
       "Memakai imperative: Press the button. Do not open the cover.",
       "Always dan never menegaskan aturan: Always unplug it before cleaning.",
       "Keterangan cara memakai adverb: carefully, slowly, gently, tightly."],
      "Turn off the lamp. Wait until it cools down. Then remove the bulb carefully.",
      "Kamu akan menemukannya pada alat elektronik, aplikasi, gim, obat, dan tips keamanan digital.",
      "Make sure bukan berarti membuat yakin orang lain, melainkan pastikan: Make sure the lid is closed.")
S = ("HOW TO SET UP YOUR DESK LAMP\n1. Take the lamp and the cable out of the box.\n2. Screw the bulb in gently. Do not touch it with wet hands.\n3. Connect the cable to the lamp, then plug it in.\n"
     "4. Press the round button once for warm light and twice for bright light.\n5. Hold the button for three seconds to switch it off.\nWarning: Always unplug the lamp before changing the bulb.")
mc(1, "How do you get bright light?", ["Press the button twice", "Press the button once", "Hold the button", "Unplug the lamp"], "Langkah 4: twice for bright light.", "Baca langkah keempat.", S)
mc(2, "What should you do before changing the bulb?", ["Unplug the lamp", "Press the button twice", "Wet your hands", "Hold the cable for three seconds"], "Peringatan: Always unplug the lamp before changing the bulb.", "Baca bagian Warning.", S)
mc(3, "Why does the manual forbid touching the bulb with wet hands?", ["To prevent an electric shock", "To keep the box clean", "To make the light warmer", "To save the button from dust"], "Air membuat listrik lebih mudah mengalir ke tubuh, sehingga berbahaya.", "Hubungkan air dengan listrik.", S)
urut(2, "Put the steps in order.", ["Take the lamp out of the box.", "Screw the bulb in.", "Connect the cable and plug it in.", "Press the button to turn on the light.", "Hold the button to switch it off."], "Urutannya mengikuti manual dari membuka kotak sampai mematikan lampu.", "Lampu tidak dapat dimatikan sebelum dinyalakan.", S)
S = ("STAY SAFE ONLINE: 5 QUICK TIPS\n1. Create a long password. Mix words, numbers, and symbols.\n2. Never share your password or verification code, even with a friend.\n"
     "3. Think before you click. If a link looks strange, don't open it.\n4. Always log out when you use a shared computer.\n5. If someone makes you feel uncomfortable, stop replying, keep the messages, and tell an adult you trust.")
mc(1, "What should you do after using a shared computer?", ["Log out", "Share the code", "Click the link", "Write the password on it"], "Tip 4: Always log out when you use a shared computer.", "Cari kata shared computer.", S)
mc(2, "Why does the text suggest keeping the messages?", ["They can be used as evidence", "They can be sold later", "They make the phone faster", "They are fun to reread"], "Pesan yang disimpan dapat ditunjukkan kepada orang dewasa sebagai bukti.", "Apa yang diperlukan orang dewasa untuk membantu?", S)
mc(3, "Your classmate asks for your verification code \"just to help you\". What does the text suggest?", ["Don't give the code to them", "Give the code but not the password", "Send the code and then log out", "Give the code if they promise"], "Tip 2 melarang membagikan kode verifikasi, bahkan kepada teman.", "Perhatikan kata even with a friend.", S)
tf(1, "According to the text, a password should be long.", True, "Tip 1: Create a long password.", "Baca tip pertama.", S)
S = ("HOW TO MAKE A PLANT POT FROM A BOTTLE\nYou need: a used plastic bottle, scissors, a nail, soil, seeds.\nSteps: First, cut the bottle in half. Next, make small holes in the bottom with the nail so that extra water can drain out. "
     "After that, fill the bottom half with soil. Then plant the seeds about one centimeter deep and water them lightly. Finally, put the pot in a sunny place. Cut the bottle slowly to avoid hurting yourself.")
mc(1, "Which tool is used to make the holes?", ["A nail", "Scissors", "A spoon", "A seed"], "Teks: make small holes in the bottom with the nail.", "Cari kata holes.", S)
mc(3, "What could happen if there were no holes in the pot?", ["The roots could rot in too much water", "The seeds would grow without soil", "The bottle would become glass", "The sun could not reach the pot"], "Lubang membuang air berlebih; tanpa lubang, akar terendam.", "Apa fungsi lubang menurut kata so that?", S)
mc(1, "What is the purpose of a procedure text?", ["To explain how to do something", "To entertain with a fairy tale", "To describe a famous person", "To report yesterday's event"], "Procedure text memandu pembaca melakukan sesuatu selangkah demi selangkah.", "Pikirkan resep dan manual.")
mc(2, "Choose the best instruction.", ["Handle the glass carefully.", "Handle the glass careful.", "Handle careful the glass.", "You handling the glass carefully."], "Handle adalah kata kerja, sehingga diterangkan adverb carefully.", "Yang menerangkan kata kerja biasanya berakhiran -ly.")
fill(1, "___ open the oven while the cake is baking.", ["Don't", "Doesn't", "Not", "No"], "Larangan memakai don't diikuti kata kerja dasar.", "Bentuk negative imperative untuk semua orang.")
fill(2, "Shake the bottle ___ before you open it.", ["well", "good", "better than", "goodly"], "Well adalah adverb dari good dan menerangkan cara mengocok.", "Good adalah adjective; kamu butuh bentuk adverb-nya.")
fill(2, "Make ___ that the lid is closed tightly.", ["sure", "safe", "care", "right"], "Make sure berarti pastikan.", "Ungkapan ini sering muncul di buku manual.")
tf(1, "\"Finally\" introduces the last step.", True, "Finally berarti akhirnya atau terakhir.", "Bandingkan dengan first.")
tf(2, "\"Unplug the charger\" means to connect it to the electricity.", False, "Awalan un- membalik makna, jadi unplug berarti mencabut.", "Perhatikan awalan un-.")
mc(2, "\"Keep out of reach of children\" on a medicine bottle means ...", ["store it where children can't get it", "give it to children every day", "children must keep the bottle in their room", "it is made by children"], "Out of reach berarti di luar jangkauan.", "Mengapa obat perlu diletakkan di tempat tinggi?")
mc(2, "Which sentence gives a reason for the step?", ["Dry the pan so that it doesn't rust.", "Dry the pan with a clean kitchen towel.", "Then dry the pan.", "Dry the pan for a minute."], "So that menunjukkan tujuan atau alasan.", "Cari kata penghubung yang berarti agar.")
match(1, "Match the opposites.", [("turn on", "turn off"), ("push", "pull"), ("tighten", "loosen"), ("fill", "empty")], "Kata-kata ini sering dipakai dalam petunjuk alat.", "Tighten berarti mengencangkan.")
match(2, "Match the signs with the meanings.", [("Fragile", "It breaks easily."), ("Keep refrigerated", "Store it in a cold place."), ("Out of order", "It doesn't work."), ("Wet floor", "Walk carefully or you may slip.")], "Tanda singkat membantu orang bertindak aman dan benar.", "Out of order sering ditempel pada mesin rusak.")
classify(2, "Group the parts of \"How to Make a Kite\".", {"Materials": ["two bamboo sticks", "thin paper", "a roll of string"], "Steps": ["Tie the sticks together.", "Glue the paper to the frame.", "Attach the string."]}, "Materials adalah bahan, sedangkan steps diawali kata kerja perintah.", "Mana yang diawali verb?")
classify(1, "Do or don't when using electric tools?", {"Do": ["read the manual first", "keep your hands dry", "ask an adult for help"], "Don't": ["pull the cable hard", "use a broken plug", "cover a hot lamp with cloth"]}, "Tindakan yang mencegah kecelakaan termasuk do; yang berisiko termasuk don't.", "Mana yang bisa menyebabkan kebakaran atau sengatan?")
urut(2, "Arrange the words into an instruction.", ["Always", "wash", "your hands", "before", "you cook."], "Kalimatnya: Always wash your hands before you cook.", "Always diletakkan di awal untuk menegaskan aturan.")

topik("narrative", 9, "Narrative Texts", "Panggung Kota Tunas akan mementaskan dongeng berbahasa Inggris, tetapi naskahnya belum punya akhir. Lanjutkan ceritanya!",
      "Membaca dan menulis: menganalisis tokoh, alur, dan pesan narrative serta mengembangkan akhir cerita",
      "Once Upon a Time", "Semua cerita besar punya masalah besar. Tanpa masalah, tidak ada petualangan!",
      ["Narrative text menghibur pembaca melalui cerita rekaan dan sering memuat pesan moral.",
       "Strukturnya: orientation, complication, resolution, dan kadang coda atau pesan.",
       "Umumnya memakai simple past dan action verbs: ran, found, shouted.",
       "Past continuous melatari kejadian: She was sleeping when the bird came.",
       "Direct speech memakai tanda petik: \"Help me!\" cried the fox."],
      "Orientation: A shy turtle lived by a lake. Complication: The lake began to dry. Resolution: The turtle led everyone to a new river.",
      "Membaca cerita memperkaya kosakata dan membantu kita memahami sudut pandang orang lain.",
      "Narrative berbeda dari recount. Recount menceritakan pengalaman; narrative berpusat pada masalah dan penyelesaiannya.")
S = ("Long ago, a village had only one well. A stone giant sat beside it and let nobody drink. The strongest men tried to push him away, but he didn't move. "
     "One evening, a girl named Sari came with an empty jar. She didn't push. Instead, she asked, \"Why are you sitting here?\" The giant was silent for a moment. \"My foot is stuck,\" he whispered. \"No one has ever asked.\" "
     "Sari called the villagers. Together, they dug around his foot and set him free. From that day on, the giant carried water for everyone.")
mc(1, "Why couldn't the villagers drink from the well?", ["A giant blocked it", "The water was salty", "The well was dry", "Sari broke the jar"], "Raksasa batu duduk di samping sumur dan tidak membiarkan siapa pun minum.", "Siapa yang duduk di samping sumur?", S)
mc(2, "What did Sari do differently from the strong men?", ["She asked the giant a question", "She pushed harder than them", "She ran away from the well", "She brought a sharper tool"], "Teks: She didn't push. Instead, she asked ...", "Cari kata Instead.", S)
mc(3, "What is the moral of the story?", ["Understanding a problem can work better than force", "Strong people always solve problems", "Never talk to someone you don't know in the evening", "Every village needs two wells"], "Kekuatan gagal, tetapi pertanyaan Sari mengungkap penyebab sebenarnya.", "Bandingkan hasil dari mendorong dan bertanya.", S)
tf(2, "The giant refused to move because he hated the villagers.", False, "Kakinya terjepit; ia tidak bisa bergerak, dan tidak ada yang pernah bertanya.", "Baca apa yang dibisikkan raksasa.", S)
S = ("Kirana was painting in her room when the brush began to shake. It drew a door on the wall, all by itself. She turned the painted handle and stepped into a city with no colors. "
     "\"Our colors fade when people stop noticing small things,\" said a gray cat. Kirana looked closely. She noticed the pattern on a leaf, the shape of a cloud, and the kindness in an old man's smile. "
     "Each time, a color returned. When the last one, blue, came back, she woke up at her desk with blue paint on her fingers.")
mc(1, "What was Kirana doing when the brush shook?", ["Painting", "Sleeping", "Walking", "Cooking"], "Kalimat pertama: Kirana was painting in her room.", "Cari was + verb-ing.", S)
mc(2, "How did the colors return to the city?", ["Kirana noticed small things", "The cat painted the walls", "The old man sold paint", "Rain washed the streets"], "Setiap kali ia memperhatikan hal kecil, satu warna kembali.", "Apa penyebab warna memudar menurut kucing?", S)
mc(3, "Why does the writer mention the blue paint on her fingers at the end?", ["To suggest the adventure may have been real", "To show that she is a careless painter", "To explain the price of blue paint", "To prove that the cat was blue"], "Cat biru menjadi petunjuk bahwa petualangannya mungkin bukan sekadar mimpi.", "Biru adalah warna terakhir yang kembali.", S)
S = ("Unfinished script from Kota Tunas Theater:\nTwo brothers inherited one small boat. Agus wanted to sell it. Bayu wanted to sail. They argued every day until the boat was full of holes because nobody took care of it. "
     "One night, a flood came. Their neighbor was trapped on her roof. The brothers looked at the broken boat, and then at each other.\n(What happens next?)")
mc(2, "What is the main complication in the story?", ["The brothers' argument leaves the boat broken when it is needed", "The neighbor wants to buy the boat from Agus", "The brothers have too many boats to sail", "The flood washes the neighbor's roof and the brothers' boat into the sea"], "Perselisihan mereka membuat perahu rusak tepat saat dibutuhkan untuk menolong.", "Gabungkan masalah kakak beradik dengan banjir.", S)
mc(3, "Which ending fits the story best?", ["They repair the boat together and save her", "They wake up and find it was all a dream", "Agus buys a new radio from the market", "The neighbor learns how to cook fish"], "Akhir itu menyelesaikan perselisihan dan menolong tetangga sekaligus.", "Pilih akhir yang menjawab kedua masalah.", S)
fill(2, "Agus was angry, ___ he picked up a hammer and helped his brother.", ["but", "because", "so that", "unless"], "But menunjukkan pertentangan antara marah dan membantu.", "Marah biasanya membuat orang enggan menolong; di sini sebaliknya.", S)
mc(1, "Which phrase often opens a narrative?", ["Once upon a time", "Yours sincerely", "Ingredients", "To whom it may concern"], "Once upon a time adalah pembuka dongeng, seperti pada zaman dahulu.", "Ingat pembuka dongeng.")
mc(1, "The part where the problem begins is called the ...", ["complication", "orientation", "resolution", "title"], "Complication adalah saat masalah muncul.", "Kata ini mirip dengan kata rumit dalam bahasa Indonesia.")
fill(1, "The prince ___ the magic key under a tree.", ["found", "find", "finding", "founded"], "Bentuk lampau find adalah found; founded berarti mendirikan.", "Cerita memakai simple past.")
fill(2, "While the dragon was sleeping, the mouse ___ the rope.", ["cut", "cutted", "cuts", "cutting"], "Cut tidak berubah bentuk dalam simple past.", "Kata kerja ini termasuk irregular yang bentuknya tetap.")
tf(1, "The resolution shows how the problem is solved.", True, "Resolution berarti penyelesaian.", "Kata kerjanya resolve, artinya menyelesaikan.")
tf(2, "The characters in a fable are usually animals that act like humans.", True, "Fable menampilkan hewan yang berbicara dan bertindak seperti manusia.", "Ingat kisah kancil.")
mc(2, "\"I'm not afraid of you!\" shouted the tiny bird. The bird is ...", ["brave", "lazy", "sleepy", "greedy"], "Berani berteriak kepada lawan yang lebih besar menunjukkan keberanian.", "Apa arti not afraid?")
mc(2, "Choose the sentence with correct direct speech.", ["\"Wait for me,\" said the rabbit.", "\"wait for me\" said the rabbit.", "Wait for me, \"said the rabbit.\"", "\"Wait for me\", Said the rabbit."], "Ucapan diapit tanda petik, diawali huruf kapital, dan koma berada sebelum petik penutup.", "Perhatikan kapital dan letak koma.")
match(1, "Match the characters with their traits.", [("She gives her food to a beggar.", "generous"), ("He never tells the truth.", "dishonest"), ("She works all day.", "hardworking"), ("He always wants more gold.", "greedy")], "Watak disimpulkan dari tindakan tokoh.", "Greedy berarti serakah.")
match(2, "Match the parts with the sentences.", [("Orientation", "A clever deer lived in a deep forest."), ("Complication", "One day, hungry crocodiles blocked the river."), ("Resolution", "The deer tricked them and crossed safely."), ("Coda", "Since then, the crocodiles have never trusted a deer.")], "Cerita bergerak dari pengenalan, masalah, penyelesaian, lalu penutup.", "Cari kalimat yang berisi masalah.")
classify(1, "Present or past?", {"Present": ["think", "bring", "fly"], "Past": ["thought", "brought", "flew"]}, "Narrative umumnya memakai bentuk past: thought, brought, flew.", "Bentuk mana yang cocok dengan yesterday?")
classify(2, "Group the words.", {"Characters": ["a wise queen", "a talking owl", "twin thieves"], "Setting": ["a frozen castle", "one stormy night", "the edge of the world"]}, "Character adalah pelaku; setting adalah tempat dan waktu.", "Siapa yang bisa berbuat sesuatu?")
urut(2, "Put the story in order.", ["A poor weaver lived alone in a small hut.", "One day, she found an injured crane.", "She took care of the bird until it could fly.", "The grateful bird flew away.", "The next morning, a roll of golden silk lay at her door."], "Pengenalan tokoh, menemukan burung, merawat, burung pergi, lalu hadiah muncul.", "Burung harus sembuh sebelum terbang.")

topik("report_en", 9, "Report Texts", "Papan informasi taman satwa hilang separuh. Lengkapi laporan tentang hewan Indonesia untuk pengunjung asing!",
      "Membaca dan menulis: memahami serta menyusun report text faktual tentang makhluk hidup dan benda",
      "Facts, Not Opinions", "Tahukah kamu, komodo menjulurkan lidah untuk mencium bau? Report text penuh fakta seperti itu.",
      ["Report text menyampaikan informasi umum tentang sesuatu berdasarkan fakta atau pengamatan.",
       "Strukturnya: general classification, lalu description (ciri, habitat, makanan, perilaku).",
       "Memakai simple present karena menyatakan fakta umum: Orangutans live in forests.",
       "Passive voice sering dipakai: The eggs are laid in the sand.",
       "Report membahas kelompok (komodo dragons), sedangkan descriptive membahas satu objek tertentu (my cat)."],
      "Proboscis monkeys are mammals. They live in Borneo and are known for their large noses.",
      "Papan informasi di museum, ensiklopedia, dan video dokumenter memakai bentuk ini.",
      "Report text bukan laporan kegiatan pribadi. Kalimat I saw a monkey yesterday termasuk recount.")
S = ("Orangutans are large apes that live in the rainforests of Borneo and Sumatra. Their name comes from the Malay words for \"person\" and \"forest\". "
     "They have long arms and reddish-brown hair. Orangutans spend most of their time in trees, where they eat mainly fruit. Every evening, they build a new nest from branches and leaves. "
     "By spreading seeds, they help the forest grow. Their homes are being lost because forests are cut down.")
mc(1, "What do orangutans mainly eat?", ["Fruit", "Fish", "Meat", "Rice"], "Teks: they eat mainly fruit.", "Cari kata eat.", S)
mc(2, "How do orangutans help the forest?", ["They spread seeds", "They cut down trees", "They build roads", "They scare other animals"], "Biji yang tersebar tumbuh menjadi pohon baru.", "Cari kalimat dengan kata help.", S)
mc(2, "Which sentence is the general classification?", ["Orangutans are large apes that live in rainforests.", "Every evening, they build a new nest from branches and leaves.", "They have long arms and reddish-brown hair.", "Their homes are being lost."], "Kalimat itu memberi tahu orangutan termasuk kelompok apa.", "Cari kalimat yang menjawab What are they?", S)
mc(3, "What can we infer from the text?", ["Losing forests threatens orangutans", "Orangutans prefer living in cities", "Orangutans use one nest all their lives", "All apes have reddish-brown hair"], "Hutan adalah rumah dan sumber makanan mereka, sehingga kehilangannya mengancam.", "Hubungkan kalimat terakhir dengan tempat hidup mereka.", S)
S = ("Animal | Group | Lives in | Active\nKomodo dragon | reptile | dry grassland | day\nProboscis monkey | mammal | mangrove forest | day\nTarsier | mammal | forest | night\nSea turtle | reptile | ocean | day and night")
mc(1, "Which animal in the table is active only at night?", ["The tarsier", "The komodo dragon", "The proboscis monkey", "The sea turtle"], "Hanya baris Tarsier yang bertuliskan night.", "Lihat kolom Active.", S)
classify(1, "Group the animals based on the table.", {"Reptile": ["Komodo dragon", "Sea turtle"], "Mammal": ["Proboscis monkey", "Tarsier"]}, "Kolom Group menunjukkan jenisnya.", "Baca kolom kedua.", S)
mc(3, "Which report sentence matches the table?", ["Proboscis monkeys live in mangrove forests.", "Tarsiers are reptiles that sleep at night.", "Komodo dragons live in the ocean.", "Sea turtles are mammals that live on land."], "Kalimat itu sesuai dengan kolom Group dan Lives in.", "Periksa setiap kalimat dengan tabel.", S)
S = ("Plastic is a material made mostly from oil and gas. It is light, strong, and waterproof, so it is used in many products. However, most plastic takes a very long time to break down. "
     "In the ocean, it breaks into tiny pieces called microplastics. These pieces are sometimes eaten by fish. Many countries now ask shops to reduce plastic bags. Reusing bags is a simple way to help.")
mc(1, "What are microplastics?", ["Tiny pieces of plastic", "A kind of small fish", "Bags made of cloth", "Strong plastic bottles"], "Teks menjelaskan it breaks into tiny pieces called microplastics.", "Cari kata called.", S)
mc(2, "The word \"it\" in \"it is used in many products\" refers to ...", ["plastic", "oil", "the ocean", "a shop"], "Kalimat itu membahas plastik yang ringan, kuat, dan kedap air.", "Apa subjek kalimat pertama?", S)
tf(2, "According to the text, most plastic disappears quickly in nature.", False, "Teks: most plastic takes a very long time to break down.", "Cari kata However.", S)
mc(1, "Which topic is suitable for a report text?", ["Indonesian volcanoes", "My last birthday", "A letter to my uncle", "How to boil an egg"], "Report membahas informasi umum tentang suatu kelompok benda atau makhluk.", "Cari topik yang umum, bukan pengalaman atau langkah.")
mc(2, "Choose the correct passive sentence.", ["Batik is made in Indonesia.", "Batik is make in Indonesia.", "Batik made is in Indonesia.", "Batik are making in Indonesia."], "Passive simple present: is/are + past participle.", "Bentuk ketiga dari make diperlukan.")
fill(1, "Penguins ___ birds, but they can't fly.", ["are", "is", "am", "was"], "Penguins jamak dan kalimatnya fakta umum, jadi memakai are.", "Subjeknya berakhiran -s.")
fill(2, "Turtle eggs are ___ in the sand.", ["laid", "lay", "laying", "lays"], "Setelah are dalam kalimat pasif dipakai past participle: laid.", "Kalimat ini pasif; pakai bentuk ketiga.")
fill(2, "Bats look like birds. ___, they are mammals.", ["However", "Therefore", "For example", "Finally"], "However menunjukkan pertentangan antara penampilan dan kenyataan.", "Kedua kalimat berlawanan dengan dugaan.")
tf(1, "Report texts mostly use the simple present tense.", True, "Fakta umum dinyatakan dengan simple present.", "Fakta seperti The sun is hot memakai tense apa?")
tf(2, "\"In my opinion, cats are the cutest animals\" is suitable for a report text.", False, "Kalimat itu opini, sedangkan report berisi fakta.", "Perhatikan frasa in my opinion.")
mc(3, "Which source is the best for a report about earthquakes?", ["A national earthquake agency's website", "A funny comment on a video", "An advertisement for new houses in the city", "A fantasy novel about giants"], "Lembaga resmi memiliki data hasil pengukuran.", "Siapa yang bertugas mengukur gempa?")
mc(3, "What is the difference between \"My cat Milo is lazy\" and \"Cats are mammals\"?", ["The first is about one cat, the second is about cats in general", "The first is about cats in general, the second is about Milo", "Both sentences are general facts about all cats", "Both sentences are opinions about one special cat"], "Milo adalah satu kucing tertentu, sedangkan cats berarti kucing pada umumnya.", "Berapa kucing yang dibicarakan tiap kalimat?")
match(1, "Match the words with the meanings.", [("habitat", "the place where an animal lives"), ("prey", "an animal that is hunted"), ("predator", "an animal that hunts others"), ("nocturnal", "active at night")], "Kosakata ini sering muncul dalam laporan tentang hewan.", "Predator dan prey adalah pasangan pemburu dan yang diburu.")
match(2, "Match the questions with the report details.", [("What does it look like?", "It has a long tail."), ("Where does it live?", "It lives in caves."), ("What does it eat?", "It eats insects."), ("What is it?", "It is a mammal.")], "Setiap rincian menjawab satu pertanyaan tentang hewan.", "Temukan kalimat dengan kata lives lebih dahulu.")
classify(2, "Fact or opinion?", {"Fact": ["Water boils at 100°C at sea level.", "Spiders have eight legs.", "Whales breathe air."], "Opinion": ["Spiders are scary.", "Whales are the most beautiful animals.", "Tea tastes better than coffee."]}, "Fakta dapat dibuktikan; opini bergantung pada perasaan orang.", "Bisakah semua orang membuktikannya dengan cara yang sama?")
urut(2, "Arrange the sentences into a short report.", ["Komodo dragons are the largest lizards in the world.", "They live on several islands in eastern Indonesia.", "On those islands, they hunt deer and wild pigs.", "After catching such prey, they can go for days without eating."], "Dimulai dari klasifikasi, habitat, makanan, lalu perilaku setelah makan.", "Frasa those islands dan such prey merujuk kalimat sebelumnya.")

topik("advertisement_en", 9, "Advertisements", "Pameran karya Kota Tunas mencari pengunjung mancanegara. Buat iklan yang menarik, tetapi tetap jujur!",
      "Memirsa dan menulis: memahami tujuan, bahasa, dan ketepatan iklan serta membuat iklan yang jujur",
      "Don't Miss It!", "Iklan hanya punya beberapa detik untuk menarik perhatianmu. Apa triknya?",
      ["Advertisement mempromosikan barang, jasa, acara, atau gagasan.",
       "Unsurnya: headline, product details, price atau offer, contact, dan call to action.",
       "Bahasa iklan memakai adjective kuat dan imperative: Try it today!",
       "Perhatikan syarat: terms apply, while stocks last, valid until, limited offer.",
       "Iklan yang jujur tidak menyembunyikan syarat atau melebih-lebihkan khasiat."],
      "Handmade Batik Bags! Light, strong, and unique. Only Rp75,000 each. Visit our stand today!",
      "Kemampuan ini membantumu berbelanja dengan cermat dan mempromosikan karya sekolah.",
      "Up to 50% off bukan berarti semua barang diskon 50%. Up to berarti paling tinggi 50%.")
S = ("KOTA TUNAS CREATIVE FAIR\nOne city, a hundred ideas!\nSee student robots, taste local food, and join a free batik workshop.\nSaturday–Sunday, 5–6 December, 9 a.m.–8 p.m., City Park\n"
     "Tickets: Rp10,000 (free for children under 7)\nBring your own bottle and get a free drink!\nCall Naya for more information.")
mc(1, "What is being advertised?", ["A creative fair", "A robot shop", "A new school", "A batik museum"], "Judul iklan menyebut Kota Tunas Creative Fair.", "Baca headline-nya.", S)
mc(2, "Who can enter without paying?", ["A six-year-old child", "A grade 9 student", "A teacher with a bottle", "A robot maker"], "Free for children under 7 berarti anak di bawah tujuh tahun gratis.", "Apa arti under 7?", S)
angka(2, "Two adults and a five-year-old child visit for one day. How much do they pay (in rupiah)?", 20000, "rupiah", "2*10000", "Anak lima tahun gratis, jadi 2 × 10.000 = 20.000 rupiah.", "Hitung hanya pengunjung yang harus membayar.", S)
mc(3, "What is the organizer's hidden message in the free drink offer?", ["To encourage people to reduce plastic waste", "To sell more plastic bottles at the park", "To show that the food is too salty", "To make people buy a second ticket"], "Hadiah itu mendorong orang membawa botol sendiri, sehingga gelas plastik berkurang.", "Apa manfaatnya jika semua orang membawa botol?", S)
S = ("SPEEDY SHOES: UP TO 60% OFF!\nRun faster than the wind! Everybody is wearing them!\nOnly this week. While stocks last.\n(In small print: The 60% discount is for size 45 only. Other sizes: 5% off. No returns.)")
mc(1, "Which size gets the biggest discount?", ["Size 45", "Size 38", "Size 40", "All sizes"], "Tulisan kecil menyebut diskon 60% hanya untuk ukuran 45.", "Baca bagian small print.", S)
angka(2, "A pair in size 39 normally costs Rp200,000. How much is the discount (in rupiah)?", 10000, "rupiah", "200000*5/100", "Ukuran 39 mendapat 5%, jadi 5% × 200.000 = 10.000 rupiah.", "Ukuran 39 termasuk other sizes.", S)
mc(2, "\"Run faster than the wind\" is ...", ["an exaggeration", "a scientific fact", "a return policy", "a price list"], "Tidak ada manusia yang dijamin lari secepat angin; ini gaya melebih-lebihkan.", "Apakah klaim itu bisa benar-benar terjadi?", S)
mc(3, "Why is the headline misleading?", ["Most buyers will get only 5% off", "The shoes are not really for sale", "The shop is open only at night", "The wind is slower than a runner"], "Angka 60% ditonjolkan, padahal hanya berlaku untuk satu ukuran.", "Bandingkan headline dengan small print.", S)
S = ("Raka's draft: \"Our robot is the best in the universe. Buy it or regret it!\"\nNaya's draft: \"Meet Tuno, a small robot that sorts plastic bottles by color. Built by grade 9 students. See it in action at Stand 12, every hour!\"")
mc(1, "What can Tuno do?", ["Sort bottles by color", "Fly over the park at night", "Cook local food", "Sell tickets"], "Naya menulis a small robot that sorts plastic bottles by color.", "Cari penjelasan setelah kata Tuno.", S)
mc(2, "Why is Naya's draft more useful for visitors?", ["It tells them what the robot does and where to see it", "It uses the biggest words in the whole universe", "It makes visitors afraid of missing the robot", "It hides the names of the student builders"], "Pengunjung mengetahui fungsi, pembuat, dan lokasi pamerannya.", "Informasi apa yang dibutuhkan pengunjung?", S)
mc(1, "What is the main purpose of an advertisement?", ["To persuade people", "To explain a scientific process", "To tell a bedtime story", "To list past events"], "Persuade berarti membujuk orang agar membeli, datang, atau melakukan sesuatu.", "Apa yang diharapkan pembuat iklan darimu?")
fill(1, "Buy one, get one ___!", ["free", "freely", "freedom", "freeze"], "Buy one, get one free berarti beli satu gratis satu.", "Artinya tanpa membayar.")
fill(2, "This offer is valid ___ 31 December.", ["until", "since", "during", "while"], "Until menunjukkan batas akhir waktu.", "Kata ini berarti sampai.")
fill(2, "Hurry! The offer ends ___.", ["soon", "yesterday", "ago", "last week"], "Hurry mendesak pembeli karena penawaran segera berakhir.", "Kata Hurry menunjukkan bahwa waktunya hampir habis.")
tf(1, "\"For sale\" means something can be bought.", True, "For sale berarti dijual, jadi orang boleh membelinya.", "Sering tertulis pada rumah atau mobil.")
tf(2, "\"Up to 30% off\" means every item is 30% cheaper.", False, "Up to menunjukkan batas tertinggi, jadi sebagian barang mungkin diskonnya lebih kecil.", "Up to berarti paling tinggi.")
tf(2, "\"Sold out\" means there are no more tickets or items left.", True, "Sold out berarti habis terjual.", "Apa yang terjadi bila semua sudah dibeli?")
mc(3, "Which advertisement claim can be checked?", ["The bag weighs 300 grams.", "The bag will change your life.", "Everyone loves this bag.", "It's the coolest bag ever."], "Berat tas dapat ditimbang, sedangkan klaim lain hanya kesan.", "Mana yang bisa diukur dengan alat?")
mc(2, "Choose the best slogan for a school library.", ["Open a Book, Open the World", "Books Are Heavy, Be Careful", "We Have Some Books Here", "Library: It Is a Room"], "Slogan itu singkat, berirama, dan memuat gagasan positif.", "Pilih yang mudah diingat dan mengajak.")
match(1, "Match the parts of an ad with the examples.", [("Headline", "Fresh Juice, Fresh Day!"), ("Price", "Rp8,000 a glass"), ("Call to action", "Order now!"), ("Location", "Stand 7, City Park")], "Headline menarik perhatian, dan call to action menyuruh pembaca bertindak.", "Call to action memakai kata kerja perintah yang mendesak.")
match(2, "Match the phrases with the meanings.", [("while stocks last", "until the products run out"), ("second-hand", "already used by someone"), ("brand new", "completely new"), ("half price", "50% cheaper")], "Frasa ini sering muncul dalam iklan jual beli.", "Second-hand berarti bukan pembeli pertama.")
classify(1, "Goods or services?", {"Goods": ["shoes", "a phone case", "a schoolbag"], "Services": ["a haircut", "bike repair", "swimming lessons"]}, "Goods adalah barang yang bisa dipegang; services adalah jasa.", "Bisakah kamu membawanya pulang di dalam tas?")
classify(2, "Honest or misleading?", {"Honest": ["10% off for all books this week", "Made of cotton and wool", "Batteries not included"], "Misleading": ["Become a genius in one day!", "Never gets old, forever!", "The only phone you'll ever need!"]}, "Klaim jujur dapat diperiksa; klaim menyesatkan menjanjikan hal mustahil.", "Apakah janji itu masuk akal?")
B.lanjut("narrative")
mc(2, "Which sentence shows the past continuous?", ["The king was reading when the bell rang.", "The king reads a letter every night.", "The king read a letter last night.", "The king will read the letter."], "Past continuous memakai was/were + verb-ing.", "Cari kegiatan yang sedang berlangsung pada masa lampau.")
B.lanjut("report_en")
fill(1, "Komodo dragons use ___ tongues to smell.", ["their", "they", "them", "theirs"], "Sebelum kata benda tongues dipakai kata milik their.", "Kamu butuh kata milik untuk they.")
B.lanjut("advertisement_en")
urut(1, "Arrange the words into an advertisement line.", ["Try", "our", "new", "mango juice", "today!"], "Kalimatnya: Try our new mango juice today!", "Awali dengan kata kerja ajakan dan akhiri dengan waktu.")
