NÃO OLHE PARA TRÁS — ESCOLA ABANDONADA
Projeto-base 3D para Android feito em Godot 4.3+

IMPORTANTE
Este pacote contém o PROJETO-FONTE do jogo, não um APK compilado.
O ambiente usado para gerar este pacote não possui Godot nem Android SDK,
portanto não foi possível compilar ou testar um APK aqui.

COMO GERAR O APK
1. Instale Godot 4.3 ou mais recente.
2. Abra o arquivo project.godot.
3. Execute o projeto no computador para testar.
4. Em Godot, instale os Android Build Templates (Editor > Manage Export Templates).
5. Configure o Android SDK/JDK em Editor Settings > Export > Android.
6. Em Project > Export, crie um preset Android.
7. Configure package name, versão e assinatura de release; exporte o APK.

CONTROLES
- Teclado: WASD ou setas; Shift para correr; mouse para olhar.
- Celular: setas na tela para mover; arraste a área direita para olhar.
- Botões na tela: lanterna, agachar e correr.

OBJETIVO
Encontre as três chaves douradas e chegue ao portão principal.
Evite a criatura que patrulha a escola e persegue o jogador quando se aproxima.

NOTAS DE DESENVOLVIMENTO
Este é um protótipo inicial com cenário 3D construído com geometria simples.
Modelos artísticos, áudio, animações, otimização final e testes em aparelhos
Android ainda precisam ser adicionados antes de uma publicação final.

BUILD NA NUVEM
Consulte BUILD_ANDROID.md. O workflow .github/workflows/android-apk.yml compila um APK de depuração ARM64 no GitHub Actions.
