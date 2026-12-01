# Automação Sand Castle → InspectorADE

App para Mac que cadastra no InspectorADE os trabalhos da Sand Castle que não entram sozinhos (os que não têm iA). Ele copia os dados, preenche o checklist, anexa a carta certa e gera um relatório da rodada em PDF.

## Instalar ou atualizar

Requisitos: Mac com Apple Silicon (M1 ou mais novo) e macOS 12 ou mais novo.

Abra o **Terminal** e cole:

```bash
curl -fsSL https://raw.githubusercontent.com/Brutus05/automacao-sandcastle-releases/main/install.sh | bash
```

O instalador baixa a versão mais nova, instala em **Aplicativos** e abre o app. Para atualizar, rode o mesmo comando: as senhas memorizadas, os checklists e os relatórios são mantidos.

## Primeiro uso

1. Faça login na Sand Castle e no InspectorADE dentro do app. O app pergunta se quer memorizar a senha, que fica no Chaveiro do macOS.
2. Rode primeiro no **Modo teste**: ele preenche o formulário, mas não salva nada.
3. Quando estiver tudo certo, use o **Modo autônomo**.

Os relatórios ficam em `~/Library/Application Support/Automacao Sand Castle/Relatorios`. O botão **Relatórios** no app abre essa pasta.

## Desinstalar

```bash
rm -rf "/Applications/Automacao Sand Castle.app" "$HOME/Applications/Automacao Sand Castle.app"
# para apagar também senhas, checklists e relatórios:
rm -rf "$HOME/Library/Application Support/Automacao Sand Castle"
```
