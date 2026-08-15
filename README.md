# dsh-ptbr — DeepSeek Harness em Português (Brasil)

Tradução completa da interface do [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) para **Português (Brasil)**.

Adiciona o idioma **"Português (Brasil)"** como terceira opção no seletor de idioma (ao lado de 中文 e English), traduzindo **~700 textos** em **28 pacotes** da interface (chat, configurações, modelos, plugins, subagentes, workflow, jobs, tema, permissões, etc.).

> **Nota:** texto que não for coberto por esta tradução cai em inglês (não mais em chinês, comportamento padrão do Harness).

## Preview

![DeepSeek Harness em Português (Brasil)](docs/screenshot-pt-br.png)

---

## Como funciona

O DeepSeek Harness (v0.1.0-rc.6) guarda as strings de idioma dentro de cada pacote `@deepseek-ai/*` em `node_modules`, nos arquivos `lib/client.js`. Cada pacote registra dicionários `{ zh, en }`.

Este projeto fornece, para cada pacote, uma cópia do `client.js` com o dicionário **`pt`** adicionado, além do ajuste no pacote `dsh-client-locale` que:

- adiciona `"pt"` à lista de idiomas suportados;
- adiciona "Português (Brasil)" ao seletor;
- ajusta o fallback para inglês quando uma string ainda não foi traduzida.

---

## Instalação

### Pré-requisitos

- DeepSeek Harness instalado (via `npx @deepseek-ai/dsh` ou global).
- PowerShell (Windows) ou bash (macOS/Linux).

### Windows

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

### macOS / Linux

```bash
bash install.sh
```

O instalador:

1. localiza automaticamente a pasta `node_modules/@deepseek-ai` do seu Harness;
2. cria um backup dos arquivos originais em `.backup-<data>/`;
3. copia os arquivos traduzidos.

Se a autodetecção falhar, informe o caminho manualmente:

```powershell
.\install.ps1 -Target "C:\caminho\para\node_modules\@deepseek-ai"
```

---

## Ativando o idioma

Depois de instalar:

1. Abra o Harness (`dsh web`) e vá em **Configurações > Idioma**;
2. Selecione **"Português (Brasil)"**.

Ou edite `~/.dsh/settings.yaml`:

```yaml
locale:
  preference: pt
```

---

## Revertendo

Restaure os arquivos originais a partir da pasta `.backup-<data>/` criada pelo instalador.

---

## Aviso de segurança

- Este projeto **não contém** chaves de API, credenciais ou dados pessoais.
- Ao compartilhar o seu Harness, **nunca** publique: `~/.dsh/settings.yaml`, `~/.dsh/.credentials.yaml`, `~/.dsh/sessions/`, `~/.dsh/storages/` ou qualquer arquivo `.env`.
- O `.gitignore` deste repositório já bloqueia esses arquivos por padrão.

---

## Compatibilidade

Testado com **DeepSeek Harness `0.1.0-rc.6`**. Como os arquivos são cópias dos pacotes compilados, atualizações futuras do Harness podem sobrescrever a tradução — basta executar o instalador novamente após atualizar.

---

## Licença

MIT. Os arquivos em `files/` são derivações do DeepSeek Harness (MIT, © 2026 DeepSeek). Veja [LICENSE](LICENSE).
