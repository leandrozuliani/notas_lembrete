# Projeto 2 - Notas com Lembrete

O aplicativo Notas com Lembretes foi selecionado para o Projeto Integrador do curso MIT em Mobile DevTechs. Neste app podemos criar notas com um alarme de notificação programado para aparecer para o usuário através das notificações.  

## O que o app faz

O aplicativo permite o usuário criar, editar e visualizar notas de textos e criar lembretes. 
Ele pode listar as notas existentes, adicionar lembrete a elas, com data e hora e as exibindo por notificação no aplicativo. 

### Passo a passo no terminal 

Comandos principais para baixar, executar e gerar o APK: 
```
# 1. Clona do repositorio 
git clone https://github.com/leandrozuliani/notas_lembrete.git 
cd notas_lembrete 
 
# 2. O flutter pub get vai baixar as dependências definidas no pubspec.yaml 
flutter pub get 
 
# 3. Verifica se háemulador ou aparelho externo conectado 
flutter devices 
 
# 4. Roda o aplicativo em modo debug, localmente. 
flutter run 
 
# 5. Para gerar o APK para instalacao direta no Android (usando adb) 
flutter build apk --release 
```

