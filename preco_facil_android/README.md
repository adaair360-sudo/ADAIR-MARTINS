# Preço Fácil para Android

Este APK abre o [Preço Fácil Supermercado](https://leitor-precos.apps.grok.bot/) em uma aba do navegador Android. Se o navegador não oferecer abas integradas, o app abre o mesmo endereço no navegador externo. O leitor web e o servidor que mantém os preços continuam os mesmos.

## Instalar no celular

1. Transfira o `app-release.apk` para o Android e toque nele em **Arquivos** ou **Downloads**.
2. Se o Android pedir, permita que o aplicativo usado para abrir o arquivo instale esse APK.
3. Abra **Preço Fácil** com internet. Se a hospedagem pedir login, use a conta que tem acesso ao leitor. Autorize a câmera no navegador quando for escanear um código.

## Gerar outra versão

É necessário ter o Flutter estável, o Android SDK e um JDK compatível. Verifique a instalação com `flutter doctor -v`.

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
