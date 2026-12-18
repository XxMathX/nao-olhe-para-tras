# Gerar o APK Android

O projeto contém preset Android ARM64 e workflow de compilação na nuvem.

## GitHub Actions
1. Abra a aba **Actions** do repositório.
2. Selecione **Build Android APK** e clique em **Run workflow** (ou aguarde o build após o push).
3. Quando terminar, abra a execução concluída e baixe o artefato `nao-olhe-para-tras-android-apk`.
4. Extraia o ZIP do artefato; dentro estará `nao_olhe_para_tras.apk`.
5. Transfira o APK ao Android e instale. Este APK é de depuração.

## Ambiente de compilação
Godot 4.3 + templates Android, JDK 17 e Android SDK Platform 34 / Build Tools 34.0.0.

## Limitações
Protótipo 3D com geometria simples. Ainda requer testes em aparelhos, melhoria da navegação da criatura
(atualmente persegue em linha reta), modelos, áudio, animações e otimização.
