# Ubuntu Touch para Galaxy S20 FE Snapdragon (r8q)

Tentativa de port do Ubuntu Touch (Halium) para o S20 FE 4G (SM-G780G) e 5G (SM-G781x).

**Experimental: nada daqui foi testado em um aparelho. Não há zip para flash ainda.**

## Estado

| Item | Situação |
|---|---|
| Configuração Halium do kernel | pronta, compilação em validação |
| Zip AnyKernel3 (TWRP) | pendente |
| Zip do Ubuntu Touch (TWRP) | pendente |
| Patches AppArmor da UBports para 4.19 | pendente |

## Kernel

Base: [not_samsung.sm8250-4.19](https://github.com/doubledashdot/not_samsung.sm8250-4.19)
(Linux 4.19.325, commit `a2655089`), com KernelSU e `kernel/halium.config`.

```sh
./kernel/build.sh
```

O kernel é GPL-2.0; o código-fonte é o do repositório acima.

## Antes de testar

Faça backup das partições `boot`, `dtbo`, `super` e `efs` e tenha o firmware Samsung
do seu modelo em mãos. Flashar pode inutilizar o aparelho.
