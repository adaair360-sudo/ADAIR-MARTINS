# Preço Fácil para Android

Este APK abre o [Preço Fácil Supermercado](https://leitor-precos.apps.grok.bot/) em uma aba do navegador Android. Se o navegador não oferecer abas integradas, o app abre o mesmo endereço no navegador externo. O leitor web e o servidor que mantém os preços continuam os mesmos.

## Já tenho o APK: como instalar no Samsung?

1. Baixe o arquivo `.apk` direto no Samsung. Ou conecte o celular desbloqueado ao notebook com um cabo de dados, escolha **Transferência de arquivos** na notificação USB e copie o APK para **Download**. Para essa cópia não é preciso ativar a depuração USB.
2. No Samsung, abra **Meus Arquivos → Downloads**, toque no APK e escolha **Instalar**. Se o Android pedir, permita a instalação por **Meus Arquivos** para esse APK de confiança; depois você pode retirar essa permissão.
3. Abra **Preço Fácil (teste)** (ou **Preço Fácil** na versão de distribuição) com internet. Se a hospedagem pedir login, use a conta que tem acesso ao leitor. Autorize a câmera no navegador quando for escanear um código.

## Quero criar e editar no Cursor do notebook

Se quer apenas instalar o APK, não precisa destas ferramentas. Para desenvolver:

1. Instale o [Git](https://git-scm.com/downloads) e o [Flutter SDK](https://docs.flutter.dev/install) para seu sistema. A versão usada neste projeto é **Flutter 3.50.2** (inclui Dart). Adicione a pasta `bin` do Flutter ao `PATH`; instalar só uma extensão no Cursor não instala o SDK.
2. Instale o [Android Studio](https://developer.android.com/studio) e siga a [configuração Android do Flutter](https://docs.flutter.dev/platform-integration/android/setup). No **SDK Manager**, instale a plataforma **API 36**, **Android SDK Build-Tools**, **Command-line Tools** e **Platform-Tools**. O Studio fornece Java. Não precisa criar emulador para usar seu Samsung.
3. Reabra o Cursor e abra a pasta **ADAIR-MARTINS** que contém `preco_facil_android`. No terminal do Cursor, rode `flutter doctor --android-licenses` para revisar as licenças e depois `flutter doctor -v`. Confira se **Flutter** e **Android toolchain** aparecem com ✓. Se `flutter` não for reconhecido, revise o `PATH` e reabra o Cursor.

### Gerar e guardar um APK

No Cursor, abra **Terminal → Executar Tarefa…** (Run Task) e escolha **Android: gerar APK de teste**. Não é preciso conectar o celular nem configurar chave de distribuição. A tarefa **Android: verificar ferramentas** mostra o diagnóstico quando algo não funciona.

Se preferir o terminal, a partir da raiz do projeto:

```sh
cd preco_facil_android
flutter build apk --debug
```

O arquivo fica em `preco_facil_android/build/app/outputs/flutter-apk/app-debug.apk` (a partir da raiz). Copie-o para uma pasta sua, por exemplo `Documentos/MeusAPKs/preco-facil-teste-v1.apk`, antes de gerar a próxima versão. O APK é o instalador; para continuar editando, guarde também o **código** com **Commit** e **Sync** no Cursor. A pasta `build` não vai para o Git.

### Instalar direto pelo cabo (opcional)

1. No Samsung, abra **Configurações → Sobre o telefone → Informações do software** e toque sete vezes em **Número de compilação**. Em **Opções do desenvolvedor**, ative **Depuração USB**.
2. Inclua no `PATH` do notebook a pasta `platform-tools` do SDK (veja o caminho do SDK no SDK Manager). Reabra o Cursor. Conecte **um** celular por cabo de dados, desbloqueie-o e autorize a depuração nesse computador.
3. Execute `adb devices` no terminal: deve aparecer uma linha com o número do aparelho e `device`. Se mostrar `unauthorized`, confirme o aviso no celular. Se não aparecer no Windows, confira o cabo e o [driver USB oficial da Samsung](https://developer.samsung.com/android-usb-driver).
4. Em **Executar Tarefa…**, escolha **Android: instalar no Samsung por USB**. Ela gera o APK de teste antes de instalá-lo. Se não quiser configurar o cabo, use a instalação por **Meus Arquivos** descrita acima.

A versão de teste fica separada da de distribuição. O Android só aceita uma atualização assinada com a mesma chave: um APK de teste baixado da nuvem pode ter chave diferente da gerada no seu notebook. Nesse caso, se não precisar dos dados locais da **versão de teste**, remova apenas **Preço Fácil (teste)** antes de instalar a outra cópia.

### Começar outro projeto

No terminal do Cursor, entre na pasta onde guarda seus projetos (fora de `preco_facil_android`):

- **Novo app Android:** `flutter create --platforms=android meu_app`. Abra a pasta `meu_app` no Cursor, edite `lib/main.dart` e use `flutter build apk --debug` dentro dela.
- **Programa de terminal:** `dart create -t console meu_programa`. Entre na pasta `meu_programa`, edite `bin/meu_programa.dart` e execute `dart run`.

## Gerar a versão de distribuição do Preço Fácil

Para a assinatura, use um arquivo privado `android/key.properties` ou defina `PRECO_FACIL_SIGNING_PROPERTIES` com o caminho absoluto desse arquivo. Formato:

```properties
storeFile=/caminho/privado/release.p12
storePassword=SENHA_DO_ARQUIVO
keyAlias=precofacil
keyPassword=SENHA_DA_CHAVE
```

Para uma primeira instalação sem chave anterior, `keytool -genkeypair -storetype PKCS12 -keystore release.p12 -alias precofacil -keyalg RSA -keysize 3072 -validity 10000` cria uma chave e pede a senha. Guarde a chave e as senhas em local privado; **atualizações de um APK já instalado devem usar a mesma chave**. Não envie esses arquivos para o Git.

Na pasta `preco_facil_android`, execute:

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

O arquivo para instalar é `build/app/outputs/flutter-apk/app-release.apk` (APK universal). O comando `realpath build/app/outputs/flutter-apk/app-release.apk` informa o caminho completo na sua máquina.
