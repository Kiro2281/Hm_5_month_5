# News App. Месяц 5, домашнее задание 5

## Где что находится

1. **Пагинация EveryThingPage**
   - `lib/feature/news/ui/page/everything_page.dart`: экран второй вкладки
   - `lib/feature/news/ui/adapter/news_paging_adapter.dart`: постраничная загрузка по 20 статей
2. **Экран Menu**
   - `lib/navigation/ui/page/menu_page.dart`
3. **Logout** (вкладка Menu, пункт LOGOUT)
   - `lib/feature/auth/ui/widgets/logout_dialog.dart`: модалка «Вы уверены?»
   - `lib/feature/auth/ui/bloc/auth_bloc.dart`: обработка `LogoutEvent`
   - `lib/feature/auth/domain/usecase/logout_use_case.dart`
   - `lib/feature/auth/data/repo_impl/auth_repo_impl.dart`: `logout()` очищает `FlutterSecureStorage` через `deleteAll()`
   - После очистки `MenuPage` заменяет весь стек на `LoginRoute`

## Запуск

```sh
flutter pub get
flutter run --dart-define=DEMO_AUTH=true
```

С `DEMO_AUTH=true` подходят любые непустые логин и пароль. Без этого параметра вход идёт через учебный сервер Beeceptor.

Без ключа NewsAPI показываются 47 учебных статей. Для живых новостей добавьте `--dart-define=NEWS_API_KEY=ВАШ_КЛЮЧ`.
