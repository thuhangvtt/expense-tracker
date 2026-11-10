const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { getStorage } = require('firebase-admin/storage');
const axios = require('axios');
const serviceAccount = require('./serviceAccount.json');

initializeApp({
  credential: cert(serviceAccount),
  storageBucket: 'expensetracker-cbd89.firebasestorage.app'
});

const db = getFirestore();
const bucket = getStorage().bucket();

// Danh sách 100 loại tiền tệ với mã cờ quốc gia (flagcdn.com)
const currencies = [
  { code: 'USD', symbol: '$',     name: 'United States Dollar',      flagCode: 'us' },
  { code: 'EUR', symbol: '€',     name: 'Euro',                       flagCode: 'eu' },
  { code: 'GBP', symbol: '£',     name: 'British Pound',              flagCode: 'gb' },
  { code: 'JPY', symbol: '¥',     name: 'Japanese Yen',               flagCode: 'jp' },
  { code: 'CNY', symbol: '¥',     name: 'Chinese Yuan Renminbi',      flagCode: 'cn' },
  { code: 'VND', symbol: '₫',     name: 'Vietnamese Dong',            flagCode: 'vn' },
  { code: 'KRW', symbol: '₩',     name: 'South Korean Won',           flagCode: 'kr' },
  { code: 'SGD', symbol: 'S$',    name: 'Singapore Dollar',           flagCode: 'sg' },
  { code: 'HKD', symbol: 'HK$',   name: 'Hong Kong Dollar',           flagCode: 'hk' },
  { code: 'THB', symbol: '฿',     name: 'Thai Baht',                  flagCode: 'th' },
  { code: 'MYR', symbol: 'RM',    name: 'Malaysian Ringgit',          flagCode: 'my' },
  { code: 'IDR', symbol: 'Rp',    name: 'Indonesian Rupiah',          flagCode: 'id' },
  { code: 'PHP', symbol: '₱',     name: 'Philippine Peso',            flagCode: 'ph' },
  { code: 'INR', symbol: '₹',     name: 'Indian Rupee',               flagCode: 'in' },
  { code: 'PKR', symbol: '₨',     name: 'Pakistani Rupee',            flagCode: 'pk' },
  { code: 'BDT', symbol: '৳',     name: 'Bangladeshi Taka',           flagCode: 'bd' },
  { code: 'AUD', symbol: 'A$',    name: 'Australian Dollar',          flagCode: 'au' },
  { code: 'NZD', symbol: 'NZ$',   name: 'New Zealand Dollar',         flagCode: 'nz' },
  { code: 'CAD', symbol: 'C$',    name: 'Canadian Dollar',            flagCode: 'ca' },
  { code: 'CHF', symbol: 'Fr',    name: 'Swiss Franc',                flagCode: 'ch' },
  { code: 'SEK', symbol: 'kr',    name: 'Swedish Krona',              flagCode: 'se' },
  { code: 'NOK', symbol: 'kr',    name: 'Norwegian Krone',            flagCode: 'no' },
  { code: 'DKK', symbol: 'kr',    name: 'Danish Krone',               flagCode: 'dk' },
  { code: 'PLN', symbol: 'zł',    name: 'Polish Zloty',               flagCode: 'pl' },
  { code: 'CZK', symbol: 'Kč',    name: 'Czech Koruna',               flagCode: 'cz' },
  { code: 'HUF', symbol: 'Ft',    name: 'Hungarian Forint',           flagCode: 'hu' },
  { code: 'RON', symbol: 'lei',   name: 'Romanian Leu',               flagCode: 'ro' },
  { code: 'BGN', symbol: 'лв',    name: 'Bulgarian Lev',              flagCode: 'bg' },
  { code: 'HRK', symbol: 'kn',    name: 'Croatian Kuna',              flagCode: 'hr' },
  { code: 'RSD', symbol: 'din',   name: 'Serbian Dinar',              flagCode: 'rs' },
  { code: 'RUB', symbol: '₽',     name: 'Russian Ruble',              flagCode: 'ru' },
  { code: 'UAH', symbol: '₴',     name: 'Ukrainian Hryvnia',          flagCode: 'ua' },
  { code: 'TRY', symbol: '₺',     name: 'Turkish Lira',               flagCode: 'tr' },
  { code: 'SAR', symbol: '﷼',     name: 'Saudi Arabian Riyal',        flagCode: 'sa' },
  { code: 'AED', symbol: 'د.إ',   name: 'UAE Dirham',                 flagCode: 'ae' },
  { code: 'QAR', symbol: '﷼',     name: 'Qatari Riyal',               flagCode: 'qa' },
  { code: 'KWD', symbol: 'د.ك',   name: 'Kuwaiti Dinar',              flagCode: 'kw' },
  { code: 'BHD', symbol: 'BD',    name: 'Bahraini Dinar',             flagCode: 'bh' },
  { code: 'OMR', symbol: '﷼',     name: 'Omani Rial',                 flagCode: 'om' },
  { code: 'JOD', symbol: 'JD',    name: 'Jordanian Dinar',            flagCode: 'jo' },
  { code: 'ILS', symbol: '₪',     name: 'Israeli Shekel',             flagCode: 'il' },
  { code: 'EGP', symbol: '£',     name: 'Egyptian Pound',             flagCode: 'eg' },
  { code: 'ZAR', symbol: 'R',     name: 'South African Rand',         flagCode: 'za' },
  { code: 'NGN', symbol: '₦',     name: 'Nigerian Naira',             flagCode: 'ng' },
  { code: 'GHS', symbol: '₵',     name: 'Ghanaian Cedi',              flagCode: 'gh' },
  { code: 'KES', symbol: 'KSh',   name: 'Kenyan Shilling',            flagCode: 'ke' },
  { code: 'TZS', symbol: 'TSh',   name: 'Tanzanian Shilling',         flagCode: 'tz' },
  { code: 'UGX', symbol: 'USh',   name: 'Ugandan Shilling',           flagCode: 'ug' },
  { code: 'ETB', symbol: 'Br',    name: 'Ethiopian Birr',             flagCode: 'et' },
  { code: 'MAD', symbol: 'MAD',   name: 'Moroccan Dirham',            flagCode: 'ma' },
  { code: 'DZD', symbol: 'DZD',   name: 'Algerian Dinar',             flagCode: 'dz' },
  { code: 'TND', symbol: 'DT',    name: 'Tunisian Dinar',             flagCode: 'tn' },
  { code: 'BRL', symbol: 'R$',    name: 'Brazilian Real',             flagCode: 'br' },
  { code: 'MXN', symbol: '$',     name: 'Mexican Peso',               flagCode: 'mx' },
  { code: 'ARS', symbol: '$',     name: 'Argentine Peso',             flagCode: 'ar' },
  { code: 'CLP', symbol: '$',     name: 'Chilean Peso',               flagCode: 'cl' },
  { code: 'COP', symbol: '$',     name: 'Colombian Peso',             flagCode: 'co' },
  { code: 'PEN', symbol: 'S/',    name: 'Peruvian Sol',               flagCode: 'pe' },
  { code: 'UYU', symbol: '$U',    name: 'Uruguayan Peso',             flagCode: 'uy' },
  { code: 'BOB', symbol: 'Bs.',   name: 'Bolivian Boliviano',         flagCode: 'bo' },
  { code: 'PYG', symbol: '₲',     name: 'Paraguayan Guarani',         flagCode: 'py' },
  { code: 'VES', symbol: 'Bs.S',  name: 'Venezuelan Bolivar',         flagCode: 've' },
  { code: 'GTQ', symbol: 'Q',     name: 'Guatemalan Quetzal',         flagCode: 'gt' },
  { code: 'CRC', symbol: '₡',     name: 'Costa Rican Colon',          flagCode: 'cr' },
  { code: 'DOP', symbol: 'RD$',   name: 'Dominican Peso',             flagCode: 'do' },
  { code: 'CUP', symbol: '$',     name: 'Cuban Peso',                 flagCode: 'cu' },
  { code: 'JMD', symbol: 'J$',    name: 'Jamaican Dollar',            flagCode: 'jm' },
  { code: 'TTD', symbol: 'TT$',   name: 'Trinidad and Tobago Dollar', flagCode: 'tt' },
  { code: 'TWD', symbol: 'NT$',   name: 'New Taiwan Dollar',          flagCode: 'tw' },
  { code: 'MMK', symbol: 'K',     name: 'Myanmar Kyat',               flagCode: 'mm' },
  { code: 'KHR', symbol: '៛',     name: 'Cambodian Riel',             flagCode: 'kh' },
  { code: 'LAK', symbol: '₭',     name: 'Lao Kip',                    flagCode: 'la' },
  { code: 'NPR', symbol: '₨',     name: 'Nepalese Rupee',             flagCode: 'np' },
  { code: 'LKR', symbol: '₨',     name: 'Sri Lankan Rupee',           flagCode: 'lk' },
  { code: 'MVR', symbol: 'Rf',    name: 'Maldivian Rufiyaa',          flagCode: 'mv' },
  { code: 'KZT', symbol: '₸',     name: 'Kazakhstani Tenge',          flagCode: 'kz' },
  { code: 'UZS', symbol: 'so\'m', name: 'Uzbekistani Som',            flagCode: 'uz' },
  { code: 'AZN', symbol: '₼',     name: 'Azerbaijani Manat',          flagCode: 'az' },
  { code: 'GEL', symbol: '₾',     name: 'Georgian Lari',              flagCode: 'ge' },
  { code: 'AMD', symbol: '֏',     name: 'Armenian Dram',              flagCode: 'am' },
  { code: 'BYN', symbol: 'Br',    name: 'Belarusian Ruble',           flagCode: 'by' },
  { code: 'MDL', symbol: 'L',     name: 'Moldovan Leu',               flagCode: 'md' },
  { code: 'ALL', symbol: 'L',     name: 'Albanian Lek',               flagCode: 'al' },
  { code: 'BAM', symbol: 'KM',    name: 'Bosnia-Herzegovina Mark',    flagCode: 'ba' },
  { code: 'MKD', symbol: 'ден',   name: 'Macedonian Denar',           flagCode: 'mk' },
  { code: 'ISK', symbol: 'kr',    name: 'Icelandic Krona',            flagCode: 'is' },
  { code: 'AFN', symbol: '؋',     name: 'Afghan Afghani',             flagCode: 'af' },
  { code: 'IRR', symbol: '﷼',     name: 'Iranian Rial',               flagCode: 'ir' },
  { code: 'IQD', symbol: 'ع.د',   name: 'Iraqi Dinar',                flagCode: 'iq' },
  { code: 'LBP', symbol: 'ل.ل',   name: 'Lebanese Pound',             flagCode: 'lb' },
  { code: 'SYP', symbol: '£',     name: 'Syrian Pound',               flagCode: 'sy' },
  { code: 'YER', symbol: '﷼',     name: 'Yemeni Rial',                flagCode: 'ye' },
  { code: 'AOA', symbol: 'Kz',    name: 'Angolan Kwanza',             flagCode: 'ao' },
  { code: 'XOF', symbol: 'CFA',   name: 'West African CFA Franc',     flagCode: 'sn' },
  { code: 'XAF', symbol: 'FCFA',  name: 'Central African CFA Franc',  flagCode: 'cm' },
  { code: 'MZN', symbol: 'MT',    name: 'Mozambican Metical',         flagCode: 'mz' },
  { code: 'ZMW', symbol: 'ZK',    name: 'Zambian Kwacha',             flagCode: 'zm' },
];

async function seed() {
  console.log(`Bắt đầu tải ${currencies.length} loại tiền tệ lên Firebase...\n`);
  let success = 0;
  let failed = 0;

  for (const curr of currencies) {
    try {
      process.stdout.write(`[${curr.code}] Đang tải ảnh cờ...`);

      //Tải ảnh cờ từ flagcdn
      const response = await axios({
        url: `https://flagcdn.com/w80/${curr.flagCode}.png`,
        method: 'GET',
        responseType: 'arraybuffer',
        timeout: 10000,
      });

      //Upload lên Firebase Storage
      const destination = `currency_flags/${curr.flagCode}.png`;
      const file = bucket.file(destination);
      await file.save(response.data, { metadata: { contentType: 'image/png' } });

      //Lấy download URL (dạng public URL chuẩn)
      const downloadUrl = `https://firebasestorage.googleapis.com/v0/b/${bucket.name}/o/${encodeURIComponent(destination)}?alt=media`;

      //Lưu vào Cloud Firestore
      await db.collection('currencies').doc(curr.code).set({
        name: curr.name,
        code: curr.code,
        symbol: curr.symbol,
        flagUrl: downloadUrl,
      });

      console.log(` Xong!`);
      success++;
    } catch (error) {
      console.log(`Lỗi: ${error.message}`);
      failed++;
    }
  }

  console.log(`Thành công: ${success} loại tiền tệ`);
  if (failed > 0) console.log(`Thất bại: ${failed} loại tiền tệ`);
  console.log(`Hoàn thành! Kiểm tra Firebase Console để xem kết quả.`);
}

seed().catch(console.error);
