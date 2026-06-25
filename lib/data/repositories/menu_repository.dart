import '../models/menu_item.dart';
import '../services/api_service.dart';

class MenuRepository {
  final ApiService _apiService;

  MenuRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<List<MenuItem>> fetchMenuItems() async {
    final allMeals = await _apiService.fetchItalianMeals();

    return _menu.asMap().entries.map((entry) {
      final i = entry.key;
      final dish = entry.value;

      // Ищем блюдо по ключевому слову в названии (TheMealDB возвращает English)
      final match = allMeals.firstWhere(
        (m) => m.name.contains(dish.keyword),
        orElse: () => allMeals[i % allMeals.length],
      );

      return MenuItem(
        id: match.id,
        name: dish.name,
        imageUrl: match.imageUrl,
        price: dish.price,
        description: dish.desc,
      );
    }).toList();
  }

  static const _menu = <({
    String name,
    String keyword,
    int price,
    String desc,
  })>[
    (
      name: 'Спагетти Болоньезе',
      keyword: 'bolognese',
      price: 680,
      desc: 'Спагетти с густым рагу из говядины и свинины, томлённым '
          'несколько часов с томатами, морковью и красным вином.',
    ),
    (
      name: 'Курица Аррабиата',
      keyword: 'arrabiata',
      price: 720,
      desc: 'Сочная куриная грудка в остром томатном соусе с чесноком, '
          'перцем чили и свежим базиликом. Подаётся с пастой.',
    ),
    (
      name: 'Пенне Аррабиата',
      keyword: 'arrabbiata',
      price: 620,
      desc: 'Пенне в огненном томатном соусе с чесноком и перцем чили. '
          'Одно из самых известных блюд римской кухни.',
    ),
    (
      name: 'Пицца Маргарита',
      keyword: 'margherita',
      price: 590,
      desc: 'Классическая неаполитанская пицца на тонком тесте с томатным '
          'соусом, свежей моцареллой буффало и ароматным базиликом.',
    ),
    (
      name: 'Пицца Джузеппе',
      keyword: 'giuseppe',
      price: 650,
      desc: 'Пицца с пикантным мясным фаршем, сладким перцем и томатным '
          'соусом. Сытная классика итальянской пиццерии.',
    ),
    (
      name: 'Ризотто по-милански',
      keyword: 'risotto',
      price: 850,
      desc: 'Кремовое ризотто с шафраном и пармезаном — гордость миланской '
          'кухни. Готовится на основе белого вина и тёртого пармезана.',
    ),
    (
      name: 'Спагетти Карбонара',
      keyword: 'carbonara',
      price: 700,
      desc: 'Спагетти с соусом из яиц, пекорино романо, гуанчале и чёрного '
          'перца. Аутентичный римский рецепт без сливок.',
    ),
    (
      name: 'Панна Котта с клубникой',
      keyword: 'panna',
      price: 480,
      desc: 'Нежный сливочный десерт из Пьемонта с клубничным соусом '
          'и листиком свежей мяты.',
    ),
    (
      name: 'Паста с тунцом',
      keyword: 'tuna',
      price: 560,
      desc: 'Паста с тунцом, каперсами, оливками и томатами. '
          'Лёгкое средиземноморское блюдо.',
    ),
    (
      name: 'Курица по-милански',
      keyword: 'milanese',
      price: 750,
      desc: 'Тонкая куриная отбивная в панировке из пармезана, обжаренная '
          'до золотистой корочки. Классика ломбардской кухни.',
    ),
  ];
}
