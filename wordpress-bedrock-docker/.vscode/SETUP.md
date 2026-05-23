# Configuração do VS Code — PHP WordPress

Guia completo para configurar o VS Code com o profile e extensões do projeto.

---

## 1. Importar o Profile PHP WordPress

O arquivo `php-wordpress.code-profile` na raiz do projeto contém todas as extensões e configurações em um único arquivo importável.

**Via Command Palette (recomendado):**

1. Abra o VS Code
2. Pressione `Ctrl+Shift+P` (Windows/Linux) ou `Cmd+Shift+P` (Mac)
3. Digite `Profiles: Import Profile`
4. Selecione o arquivo `php-wordpress.code-profile` na raiz do projeto
5. Clique em **Create Profile**
6. O VS Code instala todas as extensões automaticamente

**Via menu:**

`File → Preferences → Profiles → Import Profile...`

---

## 2. Ativar o Profile no workspace

Após importar, ative o profile para este projeto:

1. `Ctrl+Shift+P` → `Profiles: Switch Profile`
2. Selecione **PHP WordPress**

> O profile fica salvo globalmente no VS Code. Você pode alternar entre profiles por projeto conforme necessário.

---

## 3. Extensões incluídas no profile

| Extensão | ID | Função |
|---|---|---|
| PHP Debug | `xdebug.php-debug` | Integração Xdebug |
| PHP Intelephense | `bmewburn.vscode-intelephense-client` | Autocomplete, go-to-definition |
| PHP CS Fixer | `junstyle.php-cs-fixer` | Formatação PSR-12 ao salvar |
| PHP Namespace Resolver | `mehedidracula.php-namespace-resolver` | Importa `use` automaticamente |
| WordPress Snippets | `wordpresstoolbox.wordpress-snippets` | Snippets de funções WP |
| Docker | `ms-azuretools.vscode-docker` | Gerencia containers no VS Code |
| Dev Containers | `ms-vscode-remote.remote-containers` | Abre projeto dentro do container |
| GitLens | `eamodio.gitlens` | Git blame, histórico por linha |
| Error Lens | `usernamehm.error-lens` | Erros inline no editor |
| SonarLint | `sonarsource.sonarlint-vscode` | Análise estática de qualidade |
| EditorConfig | `editorconfig.editorconfig` | Respeita `.editorconfig` |
| DotENV | `mikestead.dotenv` | Highlight em arquivos `.env` |
| YAML | `redhat.vscode-yaml` | Suporte a docker-compose |
| Thunder Client | `rangav.vscode-thunder-client` | REST client embutido |
| Tailwind CSS | `bradlc.vscode-tailwindcss` | Autocomplete Tailwind (tema Sage) |

---

## 4. Configurações do workspace

O arquivo `.vscode/settings.json` já está configurado com:

- **Formatação automática** ao salvar com PHP CS Fixer (PSR-12)
- **Intelephense** apontando para PHP 8.3 com stubs do WordPress
- **Busca e file watcher** excluem `vendor/`, `web/wp/` e `web/app/uploads/` (evita lentidão)
- **Associações** de arquivo para `.env`, `docker-compose*.yml` e `Dockerfile*`

Essas configurações ficam versionadas no repositório e têm prioridade sobre as do profile.

---

## 5. Configurar Xdebug

O `launch.json` já está configurado. Para usar:

**Pré-requisitos:**
- Container DEV rodando (`make up`)
- `XDEBUG_MODE=debug` no `.env`

**Passos:**

1. Coloque um breakpoint no código (clique na margem da linha)
2. Vá em **Run and Debug** (`Ctrl+Shift+D`)
3. Selecione **"PHP: Xdebug (Docker DEV)"** no dropdown
4. Clique em ▶ ou pressione `F5`
5. Acesse a página no browser — o VS Code para no breakpoint

**Se o breakpoint não parar:**

1. Troque para **"PHP: Xdebug (verbose log)"** e tente novamente
2. Veja o painel **Output → PHP Debug** para diagnosticar
3. Verifique se `XDEBUG_MODE=debug` está no `.env` e se o container foi reiniciado após a mudança (`make restart`)

---

## 6. WordPress Stubs (autocomplete completo)

Para o Intelephense autocompletar funções do WordPress, instale os stubs via Composer após inicializar o Bedrock:

```bash
make shell
composer require --dev php-stubs/wordpress-stubs
```

O `settings.json` já inclui `"wordpress"` na lista de stubs do Intelephense.

---

## 7. Abrir o projeto dentro do container (Dev Containers)

Com a extensão **Dev Containers** é possível abrir o VS Code já dentro do container PHP, com acesso direto ao WP-CLI, Composer e PHP:

1. Certifique-se que os containers estão rodando (`make up`)
2. `Ctrl+Shift+P` → `Dev Containers: Attach to Running Container`
3. Selecione **wp_php**

> Neste modo o terminal integrado do VS Code já está dentro do container — sem precisar de `make shell`.
