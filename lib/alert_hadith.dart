/// Protiti wakto-r jonno ekta hadis. Oi wakto-r shob notification-e sheī hadis.
/// IMPORTANT: Release-er age ekjon alim/mufti diye text, translation ar
/// hadis number (edition-bhede alada) verify korben.
class AlertHadith {
  final String text; // Bangla meaning
  final String ref;
  const AlertHadith(this.text, this.ref);
}

// Index: 0=Fajr, 1=Dhuhr, 2=Asr, 3=Maghrib, 4=Isha
const prayerHadith = [
  AlertHadith('মুনাফিকদের জন্য ফজর ও এশার নামায সবচেয়ে ভারী। এর সওয়াব জানলে তারা হামাগুড়ি দিয়ে হলেও আসত।', 'Sahih al-Bukhari 657; Muslim 651'),
  AlertHadith('কিয়ামতের দিন বান্দার কাছ থেকে সবার আগে নামাযের হিসাব নেওয়া হবে।', 'Sunan at-Tirmidhi 413'),
  AlertHadith('যে আসরের নামায ছেড়ে দিল, তার আমল নষ্ট হয়ে গেল।', 'Sahih al-Bukhari 553'),
  AlertHadith('আমাদের ও তাদের মাঝে চুক্তি হলো নামায; যে তা ছেড়ে দিল সে কুফরি করল।', 'Sunan at-Tirmidhi 2621'),
  AlertHadith('বান্দা ও শিরক-কুফরের মাঝে পার্থক্য হলো নামায ছেড়ে দেওয়া।', 'Sahih Muslim 82'),
];

AlertHadith pickHadith(int prayer) => prayerHadith[prayer];
