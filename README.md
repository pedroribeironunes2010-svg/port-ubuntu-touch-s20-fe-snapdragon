# Ubuntu Touch para Galaxy S20 FE Snapdragon (r8q)

Tentativa de port do Ubuntu Touch (Halium) para o S20 FE 4G (SM-G780G) e 5G (SM-G781x).

**Experimental: nada daqui foi testado em um aparelho.**

## Estado

| Item | Situação |
|---|---|
| Configuração Halium do kernel | compila (clang 20); `MEMCG` desligado |
| Zip AnyKernel3 (TWRP), só kernel | gerado por `kernel/package.sh`, sem teste de boot |
| Zip do Ubuntu Touch (TWRP) | scripts em `ut/`, `ut/build-zip.sh`; sem teste em aparelho |
| AppArmor | ativado pelo cmdline no zip do Ubuntu Touch; sem os patches da UBports, apps podem falhar |

## Kernel

Base: [not_samsung.sm8250-4.19](https://github.com/doubledashdot/not_samsung.sm8250-4.19)
(Linux 4.19.325, commit `a2655089`), com KernelSU e `kernel/halium.config`.

```sh
./kernel/build.sh
./kernel/package.sh   # zip em work/
```

O kernel é GPL-2.0; o código-fonte é o do repositório acima.

## Antes de testar

- O zip do kernel troca apenas `boot` e `dtbo`; **não instala o Ubuntu Touch**.
- O zip do Ubuntu Touch **substitui o Android e apaga os dados**: no TWRP, faça Format Data,
  reinicie o TWRP e flashe o zip.
- A base suporta LineageOS/AOSP ou One UI 14+. Não use em One UI 11 a 13.
- O KernelSU desta base dá root ao `adb shell` sem pedir aprovação.
- Só há overlays `dtbo` da região `eur` (G780G/G781B); outras variantes não foram verificadas.
- Faça backup de `boot` e `dtbo` no TWRP e restaure os dois se houver bootloop.

Faça backup das partições `boot`, `dtbo`, `super` e `efs` e tenha o firmware Samsung
do seu modelo em mãos. Flashar pode inutilizar o aparelho.

## Arquivos

| Arquivo | Para que serve |
|---|---|
| `kernel/halium.config` | opções do kernel que o Ubuntu Touch/Halium precisa |
| `kernel/build.sh` | baixa o código do kernel e compila |
| `kernel/package.sh` | empacota o kernel em zip AnyKernel3 |
| `ut/build-zip.sh` | monta o zip do Ubuntu Touch (boot, dtbo, sistema) |
| `ut/overlay.py` | permissões de hardware (udev) e serviço do Wi-Fi no sistema |
| `ut/META-INF/.../update-binary` | instalador executado pelo TWRP |
| `ut/META-INF/.../updater-script` | arquivo exigido pelo formato de zip do TWRP, sem função |
| `.gitignore` | impede o envio de arquivos gerados |

O zip do kernel pronto está em `dist/` (experimental; fonte: commit `a2655089` da base acima, com `kernel/halium.config`).
O zip do Ubuntu Touch (~900 MB) não cabe no git: vai na aba **Releases** ou é gerado com `ut/build-zip.sh`.
