# Anotações

Aplicativo de notas com lembrete no próprio celular. Trabalho da UC 19, Projeto Integrador, da pós MIT em Mobile DevTechs (Faculdade de Tecnologia SENAI).

A ideia é anotar um texto e, se quiser, marcar um horário para o aparelho avisar.

## O que o app faz

- Cria nota com título e conteúdo. A data de criação é gravada sozinha.
- Lembrete opcional, escolhendo data e hora. Horário que já passou é recusado, com um aviso na tela.
- Edita a nota e o lembrete. Se o horário muda, o aviso antigo é cancelado e outro é marcado.
- Exclui a nota depois de uma confirmação, e cancela o aviso dela.
- Mostra a lista por data de criação (mais recentes primeiro) ou pela data do lembrete (próximos primeiro).
- Se não tiver nota, mostra uma tela vazia.

A interface está em português. As datas aparecem como `dd/MM/yyyy HH:mm`.

## Pastas

- `lib/` código do app: modelo, banco SQLite, notificação e telas
- `android/` projeto Android
- `web/` pasta padrão do Flutter. O app foi feito para Android. Banco local e notificação não funcionam no navegador.
- `test/` teste simples do modelo da nota
- `build/app-release.apk` APK que eu já gerei e testei num celular

As pastas de iOS, macOS e Linux saíram do projeto. O trabalho é o aplicativo Android.

## Ambiente que eu usei

Não precisa ser igual. Com Flutter estável e o Android SDK instalados, o projeto deve compilar.

No meu computador a compilação foi com:

- Flutter 3.19.5 (Dart 3.3.3)
- Android SDK 34, minSdk 21, targetSdk 34
- JDK 21, o que vem no Android Studio
- Gradle 8.5

Pacotes: `sqflite`, `path`, `intl` 0.18.1, `flutter_local_notifications` 17.2.4, `timezone` e `flutter_timezone`.

O `intl` ficou em 0.18.1 porque essa versão do Flutter pede essa, por causa do `flutter_localizations`.

No Android 14 ou mais novo o build usa *core library desugaring* (`desugar_jdk_libs` 2.0.4). Sem isso o app pode fechar sozinho ao abrir.

## Rodar o APK pronto

No celular, ative a depuração USB e aceite o aviso de depuração. Conecte o cabo e, na pasta do projeto:

```bash
adb install -r build/app-release.apk
```

Dá para abrir direto pelo Flutter, se o aparelho aparecer em `flutter devices`:

```bash
flutter pub get
flutter run
```

Na primeira abertura, o Android 13 ou mais novo pede permissão de notificação. Sem ela, o lembrete não aparece.

## Compilar de novo a partir do código

```bash
flutter pub get
flutter build apk --release
```

O arquivo novo fica em `build/app/outputs/flutter-apk/app-release.apk`. O `build/app-release.apk` é a cópia que eu testei.
