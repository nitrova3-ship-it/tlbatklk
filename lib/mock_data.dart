import 'package:flutter/material.dart';
import 'models.dart';

class MockData {
  // ==================== RESTAURANTS ====================
  static final List<Restaurant> restaurants = [
    Restaurant(
      id: 'r1',
      name: 'مطعم الشيف أحمد',
      cuisine: 'مشويات مصرية أصيلة',
      emoji: '🍖',
      bgColor: '#FF8C42',
      rating: 4.8,
      reviewCount: 1240,
      deliveryTime: 30,
      deliveryFee: 15,
      minimumOrder: 80,
      tags: ['الأكثر طلباً', 'مشويات', 'مصري'],
      categories: [
        RestaurantCategory(id: 'rc1', name: '🔥 الأكثر طلباً', items: [
          MenuItem(id: 'm1', name: 'كوارع', description: 'كوارع بقري مطبوخة على النار بالبهارات الخاصة', price: 85, emoji: '🦵', isPopular: true),
          MenuItem(id: 'm2', name: 'حمام مشوي', description: 'حمام مشوي مع أرز صيادية وسلطة', price: 65, emoji: '🐦', isPopular: true),
          MenuItem(id: 'm3', name: 'كفتة حلة', description: 'كفتة لحمة بقري طازجة بالبهارات المصرية', price: 75, emoji: '🥩', isPopular: true),
        ]),
        RestaurantCategory(id: 'rc2', name: '🥩 مشويات', items: [
          MenuItem(id: 'm4', name: 'كباب حلة', description: 'كباب لحمة طازج مع خضار', price: 95, emoji: '🍢'),
          MenuItem(id: 'm5', name: 'ريش ضاني', description: 'ريش ضاني مشوية على الفحم', price: 135, emoji: '🍖'),
          MenuItem(id: 'm6', name: 'دجاج مشوي كامل', description: 'دجاج بلدي مشوي مع بهارات', price: 85, emoji: '🍗'),
          MenuItem(id: 'm7', name: 'فراخ بالليمون', description: 'صدور دجاج بالليمون والثوم', price: 70, emoji: '🍋'),
        ]),
        RestaurantCategory(id: 'rc3', name: '🍚 أرز وملوخية', items: [
          MenuItem(id: 'm8', name: 'أرز بخاري', description: 'أرز بخاري باللحم والكشمش', price: 55, emoji: '🍚'),
          MenuItem(id: 'm9', name: 'ملوخية بالأرانب', description: 'ملوخية خضراء طازجة', price: 65, emoji: '🥬'),
          MenuItem(id: 'm10', name: 'فتة لحمة', description: 'فتة لحمة بالخل والثوم والكمون', price: 75, emoji: '🍲'),
        ]),
        RestaurantCategory(id: 'rc4', name: '🥗 سلطات وشوربة', items: [
          MenuItem(id: 'm11', name: 'سلطة خضراء', description: 'طماطم، خيار، فلفل، زيتون', price: 20, emoji: '🥗'),
          MenuItem(id: 'm12', name: 'شوربة عدس', description: 'عدس أحمر مع كمون وليمون', price: 18, emoji: '🍲'),
        ]),
        RestaurantCategory(id: 'rc5', name: '🥤 مشروبات', items: [
          MenuItem(id: 'm13', name: 'عصير مانجو', description: 'طازج 100% بدون سكر مضاف', price: 22, emoji: '🥭'),
          MenuItem(id: 'm14', name: 'ليمون نعناع', description: 'بالثلج والنعناع الطازج', price: 15, emoji: '🍋'),
          MenuItem(id: 'm15', name: 'قمر الدين', description: 'مشروب مصري أصيل', price: 18, emoji: '🧃'),
        ]),
      ],
    ),
    Restaurant(
      id: 'r2',
      name: 'بيتزا ستار',
      cuisine: 'بيتزا إيطالية وباستا',
      emoji: '🍕',
      bgColor: '#D63031',
      rating: 4.5,
      reviewCount: 876,
      deliveryTime: 40,
      deliveryFee: 12,
      minimumOrder: 60,
      tags: ['بيتزا', 'إيطالي', 'عروض'],
      categories: [
        RestaurantCategory(id: 'rc6', name: '🍕 بيتزا', items: [
          MenuItem(id: 'm16', name: 'بيتزا مارجريتا', description: 'موتزاريلا كريمي وصوص طماطم طازج', price: 75, emoji: '🍕', isPopular: true),
          MenuItem(id: 'm17', name: 'بيتزا خضار', description: 'فلفل ألوان، بصل، زيتون، فطر', price: 85, emoji: '🌶️'),
          MenuItem(id: 'm18', name: 'بيتزا دجاج BBQ', description: 'دجاج مشوي مع صوص BBQ', price: 100, emoji: '🍗', isPopular: true),
          MenuItem(id: 'm19', name: 'بيتزا مكس', description: 'مأكولات بحرية مشكلة', price: 115, emoji: '🦐'),
        ]),
        RestaurantCategory(id: 'rc7', name: '🍝 باستا', items: [
          MenuItem(id: 'm20', name: 'باستا بولونيز', description: 'صوص لحم مفروم غني بالطماطم', price: 60, emoji: '🍝', isPopular: true),
          MenuItem(id: 'm21', name: 'باستا كريمة دجاج', description: 'صوص كريمة ناعم مع دجاج', price: 65, emoji: '🍜'),
          MenuItem(id: 'm22', name: 'باستا أربع جبن', description: 'موتزاريلا، بارميزان، شيدر، جودة', price: 75, emoji: '🧀'),
        ]),
        RestaurantCategory(id: 'rc8', name: '🥗 سلطات', items: [
          MenuItem(id: 'm23', name: 'سلطة سيزر', description: 'خس روماني، كروتون، صوص سيزر', price: 40, emoji: '🥗'),
          MenuItem(id: 'm24', name: 'سلطة كابريزي', description: 'طماطم طازج مع موتزاريلا وريحان', price: 45, emoji: '🍅'),
        ]),
        RestaurantCategory(id: 'rc9', name: '🍰 حلويات', items: [
          MenuItem(id: 'm25', name: 'تيراميسو', description: 'حلوى إيطالية كلاسيك', price: 45, emoji: '🍰'),
          MenuItem(id: 'm26', name: 'تشيز كيك', description: 'بالفراولة الطازجة', price: 50, emoji: '🍮'),
        ]),
      ],
    ),
    Restaurant(
      id: 'r3',
      name: 'برجر هاوس',
      cuisine: 'برجر وساندويتشات',
      emoji: '🍔',
      bgColor: '#FDCB6E',
      rating: 4.6,
      reviewCount: 2100,
      deliveryTime: 25,
      deliveryFee: 10,
      minimumOrder: 50,
      tags: ['الأسرع توصيلاً', 'برجر', 'شعبي'],
      categories: [
        RestaurantCategory(id: 'rc10', name: '🍔 برجر', items: [
          MenuItem(id: 'm27', name: 'كلاسيك برجر', description: 'لحمة بقري 200 جم مع جبن وسلطة', price: 70, emoji: '🍔', isPopular: true),
          MenuItem(id: 'm28', name: 'دبل برجر', description: 'لحمتين بقري مع جبن مزدوج', price: 100, emoji: '🍔', isPopular: true),
          MenuItem(id: 'm29', name: 'تشيكن برجر', description: 'صدر فراخ مقلي كريسبي', price: 65, emoji: '🐔'),
          MenuItem(id: 'm30', name: 'برجر مشروم', description: 'لحمة مع صوص مشروم كريمي', price: 85, emoji: '🍄'),
        ]),
        RestaurantCategory(id: 'rc11', name: '🌯 ساندويتشات', items: [
          MenuItem(id: 'm31', name: 'شاورما دجاج', description: 'دجاج متبل مع صوص ثوم وبطاطس', price: 45, emoji: '🌯', isPopular: true),
          MenuItem(id: 'm32', name: 'كلوب ساندويتش', description: 'دجاج وجبن وخضار طازج', price: 55, emoji: '🥪'),
          MenuItem(id: 'm33', name: 'هوت دوج', description: 'سجق مع مستردة وكاتشب', price: 35, emoji: '🌭'),
        ]),
        RestaurantCategory(id: 'rc12', name: '🍟 جانب', items: [
          MenuItem(id: 'm34', name: 'بطاطس مقلية', description: 'كريسبي ذهبية اللون', price: 20, emoji: '🍟'),
          MenuItem(id: 'm35', name: 'حلقات بصل', description: 'مقلية مقرمشة مع صوص', price: 25, emoji: '🧅'),
          MenuItem(id: 'm36', name: 'ويدجز', description: 'بطاطس بهارات خاصة', price: 28, emoji: '🥔'),
        ]),
      ],
    ),
    Restaurant(
      id: 'r4',
      name: 'سوشي تايم',
      cuisine: 'مطبخ ياباني أصيل',
      emoji: '🍱',
      bgColor: '#6C63FF',
      rating: 4.7,
      reviewCount: 650,
      deliveryTime: 45,
      deliveryFee: 20,
      minimumOrder: 100,
      tags: ['ياباني', 'طازج', 'فاخر'],
      categories: [
        RestaurantCategory(id: 'rc13', name: '🍣 سوشي', items: [
          MenuItem(id: 'm37', name: 'كاليفورنيا رول', description: 'جراب السرطان، أفوكادو، خيار (8 قطع)', price: 80, emoji: '🍣', isPopular: true),
          MenuItem(id: 'm38', name: 'سالمون رول', description: 'سالمون طازج، جبن كريم (8 قطع)', price: 105, emoji: '🐟', isPopular: true),
          MenuItem(id: 'm39', name: 'ماكي تونا', description: 'تونا حمراء طازجة (6 قطع)', price: 80, emoji: '🍱'),
          MenuItem(id: 'm40', name: 'دراجون رول', description: 'جمبري، أفوكادو (8 قطع)', price: 115, emoji: '🦐'),
        ]),
        RestaurantCategory(id: 'rc14', name: '🍜 حساء وشوربة', items: [
          MenuItem(id: 'm41', name: 'ميسو سوب', description: 'حساء ميسو تقليدي مع توفو', price: 28, emoji: '🍵'),
          MenuItem(id: 'm42', name: 'راميين دجاج', description: 'شوربة ياباني بالدجاج والخضار', price: 75, emoji: '🍜'),
        ]),
        RestaurantCategory(id: 'rc15', name: '🍡 حلويات يابانية', items: [
          MenuItem(id: 'm43', name: 'موتشي', description: 'حلوى أرز يابانية (6 قطع)', price: 55, emoji: '🍡'),
          MenuItem(id: 'm44', name: 'آيس كريم ماتشا', description: 'آيس كريم الشاي الأخضر', price: 40, emoji: '🍵'),
        ]),
      ],
    ),
    Restaurant(
      id: 'r5',
      name: 'كنافة وحلويات',
      cuisine: 'حلويات شرقية أصيلة',
      emoji: '🍯',
      bgColor: '#00B894',
      rating: 4.9,
      reviewCount: 1800,
      deliveryTime: 20,
      deliveryFee: 8,
      minimumOrder: 40,
      tags: ['حلويات', 'مصري', 'الأعلى تقييماً'],
      categories: [
        RestaurantCategory(id: 'rc16', name: '🍰 كنافة', items: [
          MenuItem(id: 'm45', name: 'كنافة جبن', description: 'كنافة جبن مفصولة بالعسل الأبيض', price: 45, emoji: '🍮', isPopular: true),
          MenuItem(id: 'm46', name: 'كنافة نوتيلا', description: 'كنافة بكريمة النوتيلا', price: 55, emoji: '🍫', isPopular: true),
          MenuItem(id: 'm47', name: 'كنافة مانجو', description: 'كنافة بكريمة المانجو', price: 55, emoji: '🥭'),
        ]),
        RestaurantCategory(id: 'rc17', name: '🍮 حلويات شرقية', items: [
          MenuItem(id: 'm48', name: 'أم علي', description: 'أم علي بالمكسرات والقشطة', price: 35, emoji: '🥐', isPopular: true),
          MenuItem(id: 'm49', name: 'بسبوسة', description: 'بسبوسة جوز هند بالشيرة', price: 15, emoji: '🍰'),
          MenuItem(id: 'm50', name: 'قطايف', description: 'قطايف بالمكسرات والعسل', price: 30, emoji: '🥟'),
        ]),
      ],
    ),
  ];

  // ==================== SUPERMARKET ====================
  static final List<SupermarketCategory> supermarketCategories = [
    SupermarketCategory(
      id: 's1',
      name: 'بقالة',
      emoji: '🛒',
      color: const Color(0xFFFF6B35),
      subcategories: [
        SupermarketSubcategory(id: 'sub1', name: 'أرز وبقوليات', products: [
          Product(id: 'p1', name: 'أرز مصري', price: 25, emoji: '🌾', unit: 'كيلو'),
          Product(id: 'p2', name: 'أرز بسمتي', price: 35, emoji: '🍚', unit: 'كيلو'),
          Product(id: 'p3', name: 'عدس أحمر', price: 22, emoji: '🫘', unit: 'كيلو'),
          Product(id: 'p4', name: 'فول', price: 18, emoji: '🫘', unit: 'كيلو'),
          Product(id: 'p5', name: 'حمص', price: 20, emoji: '🫘', unit: 'كيلو'),
          Product(id: 'p6', name: 'لوبيا', price: 18, emoji: '🫘', unit: 'كيلو'),
        ]),
        SupermarketSubcategory(id: 'sub2', name: 'معلبات', products: [
          Product(id: 'p7', name: 'صلصة طماطم', price: 12, emoji: '🍅', unit: 'علبة'),
          Product(id: 'p8', name: 'تونة معلبة', price: 22, emoji: '🐟', unit: 'علبة'),
          Product(id: 'p9', name: 'ذرة معلبة', price: 10, emoji: '🌽', unit: 'علبة'),
          Product(id: 'p10', name: 'فول مدمس', price: 8, emoji: '🫘', unit: 'علبة'),
          Product(id: 'p11', name: 'بازلاء', price: 9, emoji: '🟢', unit: 'علبة'),
        ]),
        SupermarketSubcategory(id: 'sub3', name: 'زيوت وتوابل', products: [
          Product(id: 'p12', name: 'زيت ذرة', price: 48, emoji: '🫙', unit: 'لتر'),
          Product(id: 'p13', name: 'زيت زيتون', price: 85, emoji: '🫒', unit: 'لتر', oldPrice: 100),
          Product(id: 'p14', name: 'ملح', price: 5, emoji: '🧂', unit: 'كيلو'),
          Product(id: 'p15', name: 'سكر', price: 20, emoji: '🍬', unit: 'كيلو'),
          Product(id: 'p16', name: 'خل أبيض', price: 10, emoji: '🫙', unit: 'لتر'),
        ]),
        SupermarketSubcategory(id: 'sub4', name: 'عجائن ومكرونة', products: [
          Product(id: 'p17', name: 'مكرونة', price: 18, emoji: '🍝', unit: 'علبة 500 جم'),
          Product(id: 'p18', name: 'شعرية', price: 10, emoji: '🍜', unit: 'علبة'),
          Product(id: 'p19', name: 'أورزو', price: 15, emoji: '🌾', unit: 'علبة'),
        ]),
      ],
    ),
    SupermarketCategory(
      id: 's2',
      name: 'ألبان وبيض',
      emoji: '🥛',
      color: const Color(0xFF6C63FF),
      subcategories: [
        SupermarketSubcategory(id: 'sub5', name: 'حليب', products: [
          Product(id: 'p20', name: 'حليب فريش', price: 22, emoji: '🥛', unit: 'لتر'),
          Product(id: 'p21', name: 'حليب UHT', price: 18, emoji: '🧃', unit: 'لتر'),
          Product(id: 'p22', name: 'لبن زبادي', price: 15, emoji: '🫙', unit: 'علبة'),
          Product(id: 'p23', name: 'لبن راب', price: 12, emoji: '🥛', unit: 'علبة'),
        ]),
        SupermarketSubcategory(id: 'sub6', name: 'جبن', products: [
          Product(id: 'p24', name: 'جبن أبيض', price: 35, emoji: '🧀', unit: 'كيلو'),
          Product(id: 'p25', name: 'جبن رومي', price: 88, emoji: '🧀', unit: 'كيلو'),
          Product(id: 'p26', name: 'جبن قريش', price: 20, emoji: '🫙', unit: 'علبة'),
          Product(id: 'p27', name: 'جبن كريم', price: 38, emoji: '🫙', unit: '200 جم', oldPrice: 45),
        ]),
        SupermarketSubcategory(id: 'sub7', name: 'زبدة وكريمة', products: [
          Product(id: 'p28', name: 'زبدة', price: 42, emoji: '🧈', unit: '200 جم'),
          Product(id: 'p29', name: 'كريمة طبخ', price: 28, emoji: '🫙', unit: '200 مل'),
          Product(id: 'p30', name: 'كريمة خفق', price: 32, emoji: '🫙', unit: '200 مل'),
        ]),
        SupermarketSubcategory(id: 'sub8', name: 'بيض', products: [
          Product(id: 'p31', name: 'بيض بلدي', price: 55, emoji: '🥚', unit: '30 بيضة'),
          Product(id: 'p32', name: 'بيض أبيض', price: 45, emoji: '🥚', unit: '30 بيضة'),
        ]),
      ],
    ),
    SupermarketCategory(
      id: 's3',
      name: 'خضروات وفاكهة',
      emoji: '🥦',
      color: const Color(0xFF00B894),
      subcategories: [
        SupermarketSubcategory(id: 'sub9', name: 'خضروات', products: [
          Product(id: 'p33', name: 'طماطم', price: 8, emoji: '🍅', unit: 'كيلو'),
          Product(id: 'p34', name: 'خيار', price: 6, emoji: '🥒', unit: 'كيلو'),
          Product(id: 'p35', name: 'جزر', price: 7, emoji: '🥕', unit: 'كيلو'),
          Product(id: 'p36', name: 'بصل', price: 5, emoji: '🧅', unit: 'كيلو'),
          Product(id: 'p37', name: 'فلفل رومي', price: 12, emoji: '🫑', unit: 'كيلو'),
          Product(id: 'p38', name: 'باذنجان', price: 8, emoji: '🍆', unit: 'كيلو'),
          Product(id: 'p39', name: 'كوسة', price: 9, emoji: '🥬', unit: 'كيلو'),
          Product(id: 'p40', name: 'ملوخية', price: 10, emoji: '🌿', unit: 'ربطة'),
        ]),
        SupermarketSubcategory(id: 'sub10', name: 'فاكهة', products: [
          Product(id: 'p41', name: 'تفاح أحمر', price: 22, emoji: '🍎', unit: 'كيلو'),
          Product(id: 'p42', name: 'موز', price: 15, emoji: '🍌', unit: 'كيلو'),
          Product(id: 'p43', name: 'برتقال', price: 12, emoji: '🍊', unit: 'كيلو'),
          Product(id: 'p44', name: 'مانجو', price: 20, emoji: '🥭', unit: 'كيلو'),
          Product(id: 'p45', name: 'عنب', price: 28, emoji: '🍇', unit: 'كيلو', oldPrice: 35),
          Product(id: 'p46', name: 'فراولة', price: 25, emoji: '🍓', unit: 'كيلو'),
        ]),
        SupermarketSubcategory(id: 'sub11', name: 'أعشاب وتوابل', products: [
          Product(id: 'p47', name: 'بقدونس', price: 3, emoji: '🌿', unit: 'ربطة'),
          Product(id: 'p48', name: 'كزبرة', price: 3, emoji: '🌿', unit: 'ربطة'),
          Product(id: 'p49', name: 'نعناع', price: 3, emoji: '🌱', unit: 'ربطة'),
          Product(id: 'p50', name: 'ثوم', price: 20, emoji: '🧄', unit: 'كيلو'),
        ]),
      ],
    ),
    SupermarketCategory(
      id: 's4',
      name: 'لحوم ودواجن',
      emoji: '🥩',
      color: const Color(0xFFD63031),
      subcategories: [
        SupermarketSubcategory(id: 'sub12', name: 'دواجن', products: [
          Product(id: 'p51', name: 'فراخ كاملة', price: 72, emoji: '🐔', unit: 'كيلو'),
          Product(id: 'p52', name: 'صدور دجاج', price: 115, emoji: '🍗', unit: 'كيلو'),
          Product(id: 'p53', name: 'أفخاذ دجاج', price: 90, emoji: '🍗', unit: 'كيلو'),
          Product(id: 'p54', name: 'أجنحة دجاج', price: 75, emoji: '🍗', unit: 'كيلو'),
        ]),
        SupermarketSubcategory(id: 'sub13', name: 'لحوم', products: [
          Product(id: 'p55', name: 'لحم بقري', price: 190, emoji: '🥩', unit: 'كيلو'),
          Product(id: 'p56', name: 'لحم ضاني', price: 225, emoji: '🍖', unit: 'كيلو'),
          Product(id: 'p57', name: 'كفتة جاهزة', price: 160, emoji: '🍖', unit: 'كيلو'),
          Product(id: 'p58', name: 'كبدة بقري', price: 140, emoji: '🥩', unit: 'كيلو'),
        ]),
        SupermarketSubcategory(id: 'sub14', name: 'مأكولات بحرية', products: [
          Product(id: 'p59', name: 'جمبري', price: 180, emoji: '🦐', unit: 'كيلو'),
          Product(id: 'p60', name: 'سمك بياض', price: 95, emoji: '🐟', unit: 'كيلو'),
          Product(id: 'p61', name: 'سمك بلطي', price: 75, emoji: '🐠', unit: 'كيلو'),
        ]),
      ],
    ),
    SupermarketCategory(
      id: 's5',
      name: 'مخبوزات',
      emoji: '🍞',
      color: const Color(0xFFFDCB6E),
      subcategories: [
        SupermarketSubcategory(id: 'sub15', name: 'خبز', products: [
          Product(id: 'p62', name: 'عيش بلدي', price: 5, emoji: '🫓', unit: 'رغيف'),
          Product(id: 'p63', name: 'خبز توست', price: 22, emoji: '🍞', unit: 'علبة'),
          Product(id: 'p64', name: 'خبز فينو', price: 3, emoji: '🥖', unit: 'حبة'),
          Product(id: 'p65', name: 'خبز طابون', price: 8, emoji: '🫓', unit: 'حبة'),
        ]),
        SupermarketSubcategory(id: 'sub16', name: 'معجنات', products: [
          Product(id: 'p66', name: 'كرواسون', price: 18, emoji: '🥐', unit: 'حبة'),
          Product(id: 'p67', name: 'سمبوسك جبن', price: 28, emoji: '🥟', unit: 'علبة 6 حبات'),
          Product(id: 'p68', name: 'فطير', price: 35, emoji: '🫓', unit: 'كيلو'),
        ]),
        SupermarketSubcategory(id: 'sub17', name: 'بسكويت وشيكولاتة', products: [
          Product(id: 'p69', name: 'بسكويت مالح', price: 15, emoji: '🍪', unit: 'علبة'),
          Product(id: 'p70', name: 'شيكولاتة حليب', price: 22, emoji: '🍫', unit: '100 جم', oldPrice: 28),
          Product(id: 'p71', name: 'مافن شوكولاتة', price: 25, emoji: '🧁', unit: 'علبة 6 حبات'),
        ]),
      ],
    ),
    SupermarketCategory(
      id: 's6',
      name: 'عناية شخصية',
      emoji: '🧴',
      color: const Color(0xFF74B9FF),
      subcategories: [
        SupermarketSubcategory(id: 'sub18', name: 'عناية بالجسم', products: [
          Product(id: 'p72', name: 'صابون استحمام', price: 18, emoji: '🧼', unit: 'قطعة'),
          Product(id: 'p73', name: 'شامبو', price: 35, emoji: '🧴', unit: '400 مل'),
          Product(id: 'p74', name: 'كريم مرطب', price: 45, emoji: '🧴', unit: '200 مل'),
        ]),
        SupermarketSubcategory(id: 'sub19', name: 'عناية بالفم', products: [
          Product(id: 'p75', name: 'معجون أسنان', price: 22, emoji: '🪥', unit: 'أنبوبة'),
          Product(id: 'p76', name: 'فرشة أسنان', price: 15, emoji: '🪥', unit: 'حبة'),
          Product(id: 'p77', name: 'غسول فم', price: 40, emoji: '🫙', unit: '500 مل'),
        ]),
        SupermarketSubcategory(id: 'sub20', name: 'منظفات منزلية', products: [
          Product(id: 'p78', name: 'سائل جلي', price: 18, emoji: '🫧', unit: 'لتر'),
          Product(id: 'p79', name: 'مسحوق غسيل', price: 55, emoji: '🫧', unit: '2 كيلو'),
          Product(id: 'p80', name: 'معطر أرضيات', price: 25, emoji: '🫙', unit: 'لتر'),
        ]),
      ],
    ),
  ];
}
