require('dotenv').config();
const mongoose = require('mongoose');
const Recipe = require('./models/Recipe');
const User = require('./models/User');
const Favorite = require('./models/Favorite');

const recipesData = [
    {
        title: 'Mercimek Çorbası',
        category: 'Çorba',
        ingredients: ['1 su bardağı kırmızı mercimek', '1 adet soğan', '1 yemek kaşığı salça', 'Tuz', 'Nane'],
        steps: ['Soğanları kavurun', 'Salça ekleyin', 'Mercimekleri ve suyu ekleyip pişirin', 'Blenderdan geçirin'],
        duration: 35,
        servings: 4,
        rating: 4.3,
        image: 'https://cdn.yemek.com/mnresize/940/940/uploads/2014/06/mercimek-corbasi-yemekcom.jpg'
    },
    {
        title: 'Karnıyarık',
        category: 'Ana Yemek',
        ingredients: ['4 adet patlıcan', '300g kıyma', '2 adet soğan', '2 adet domates', 'Biber', 'Salça'],
        steps: ['Patlıcanları alacalı soyup kızartın', 'İç harcı hazırlayın (kıyma, soğan, domates)', 'Patlıcanların içini doldurun', 'Fırında 20dk pişirin'],
        duration: 60,
        servings: 6,
        rating: 4.8,
        image: 'https://cdn.yemek.com/mnresize/940/940/uploads/2014/10/karniyarik-yemekcom.jpg'
    },
    {
        title: 'Lahmacun',
        category: 'Ana Yemek',
        ingredients: ['Hamur için un, su, maya', '300g kıyma', 'Domates', 'Biber', 'Soğan', 'Maydanoz'],
        steps: ['Hamuru mayalayın', 'İç harcı ince ince doğrayın', 'Hamuru açıp harcı yayın', 'Taş fırında (veya normal) pişirin'],
        duration: 90,
        servings: 10,
        rating: 4.5,
        image: 'https://cdn.yemek.com/mnresize/940/940/uploads/2020/04/lahmacun-yeni-one-cikan.jpg'
    },
    {
        title: 'Baklava',
        category: 'Tatlı',
        ingredients: ['Yufka', 'Ceviz veya fıstık', 'Tereyağı', 'Şerbet (şeker, su, limon)'],
        steps: ['Yufkaları arasına yağ sürerek tepsiye dizin', 'Ortasına ceviz/fıstık serpin', 'Dilimleyip fırında kızartın', 'Soğuk şerbeti sıcak tatlıya dökün'],
        duration: 120,
        servings: 12,
        rating: 5.0,
        image: 'https://cdn.yemek.com/mnresize/940/940/uploads/2020/08/ev-yapimi-cevizli-baklava-tarifi.jpg'
    },
    {
        title: 'İskender Kebap',
        category: 'Ana Yemek',
        ingredients: ['Pide', 'Döner et', 'Tereyağı', 'Domates sosu', 'Yoğurt'],
        steps: ['Pideleri küp küp doğrayın', 'Etleri kızartın', 'Pidelerin üzerine etleri koyun', 'Sos ve tereyağı dökün', 'Yanına yoğurt ekleyin'],
        duration: 45,
        servings: 2,
        rating: 4.9,
        image: 'https://cdn.yemek.com/mnresize/940/940/uploads/2016/05/ev-yapimi-iskender-kebap-tarifi.jpg'
    },
    {
        title: 'Sütlaç',
        category: 'Tatlı',
        ingredients: ['1 litre süt', '1 çay bardağı pirinç', '1 su bardağı şeker', '2 yemek kaşığı nişasta', 'Vanilya'],
        steps: ['Pirinci haşlayın', 'Süt ve şekeri ekleyip kaynatın', 'Nişastayı suyla açıp ekleyin', 'Kıvam alınca kaselere paylaştırın'],
        duration: 40,
        servings: 6,
        rating: 4.7,
        image: 'https://cdn.yemek.com/mnresize/940/940/uploads/2015/02/firin-sutlac-tarifi.jpg'
    }
];

mongoose.connect(process.env.MONGODB_URI)
    .then(async () => {
        console.log('MongoDB connected for seeding');
        await Favorite.deleteMany();
        await Recipe.deleteMany();
        await User.deleteMany();

        // Create base recipes
        await Recipe.insertMany(recipesData);

        console.log('Database seeded with 6 recipes');
        process.exit(0);
    })
    .catch(err => {
        console.error('MongoDB connection error:', err);
        process.exit(1);
    });
