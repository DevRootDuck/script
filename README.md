# KITSUNE HUB 1.1 — Roblox Studio

Pacote nativo para um jogo próprio no Roblox. Não usa executor, `loadstring`, `HttpGet` nem scripts externos.

## Estrutura

```text
KitsuneHub_Project/
├── ServerScriptService/
│   └── KitsuneHub/
│       ├── Bootstrap.server.lua
│       ├── Config.lua
│       ├── Permissions.lua
│       ├── CommandService.lua
│       └── SkinCatalog.lua
└── StarterPlayer/
    └── StarterPlayerScripts/
        └── KitsuneHub.client.lua
```

## Instalação

1. No Roblox Studio, crie uma pasta `KitsuneHub` dentro de `ServerScriptService`.
2. Dentro dela, crie quatro arquivos:
   - `Bootstrap.server.lua` como **Script**
   - `Config.lua`, `Permissions.lua`, `CommandService.lua`, `SkinCatalog.lua` como **ModuleScripts**
3. Cole o conteúdo dos arquivos correspondentes.
4. Coloque `KitsuneHub.client.lua` como **LocalScript** em `StarterPlayer > StarterPlayerScripts`.
5. Publique/execute em modo de teste com **Start Server** e pelo menos um cliente.

O Script do servidor cria automaticamente `ReplicatedStorage/KitsuneHubRemotes`, com `Request` e `Broadcast`.

## Configurar administradores

Abra `ServerScriptService/KitsuneHub/Config.lua` e adicione UserIds numéricos:

```lua
Owners = { 123456789 },
Admins = { 987654321 },
Moderators = { 111222333 },
```

Hierarquia: Owner > Admin > Moderator > Player.

- Player: comandos pessoais limitados.
- Moderator: atualmente reservado para futuras ferramentas moderativas seguras.
- Admin: comandos pessoais e aviso global.
- Owner: acesso total ao nível atual de comandos.

Não coloque a lista de permissões no LocalScript. O servidor é a autoridade.

## Comandos incluídos

- `heal`: cura o próprio jogador.
- `respawn`: recarrega o próprio personagem.
- `speed`: altera a própria velocidade entre 8 e o limite configurado (padrão 32).
- `jump`: altera o próprio pulo entre 25 e o limite configurado (padrão 80).
- `announce`: aviso global, apenas Admin/Owner.

Os comandos são executados pelo servidor, com checagem de função, limites, tipo de dados e intervalo entre solicitações. Não há comandos de abuso sobre outros jogadores.

## Skins

Edite `SkinCatalog.lua` no servidor para cadastrar presets permitidos. O cliente só recebe a lista pública e envia o ID; o servidor procura o ID no catálogo e aplica as propriedades. Isso evita que o cliente envie propriedades arbitrárias de avatar.

Os presets iniciais alteram cores e proporções do `HumanoidDescription`. Para roupas/acessórios, adicione IDs de assets que você possui ou tem autorização para usar e faça a validação no próprio módulo do catálogo.

## Pesquisa, favoritos e configurações

- Pesquisa global filtra os recursos pelo nome/descrição e permite abrir a categoria.
- Skins podem ser filtradas por categoria e favoritada durante a sessão.
- Movimento reduzido, brilho e modo compacto são preferências locais de interface.
- RightShift alterna a janela no PC; há um botão flutuante em telas com toque.

Favoritos e preferências são locais à sessão nesta versão. Para persistência entre sessões, integre DataStoreService no servidor e trate falhas/limites de requisição.

## Anti-cheat e integração

O pacote não desativa nem substitui anti-cheat. As permissões e as ações administrativas são verificadas no servidor. Como não foi fornecida a arquitetura interna do jogo nem o código do anti-cheat, não é possível afirmar que a integração com sistemas preexistentes foi validada. Antes de publicar:
- revise os RemoteEvents/RemoteFunctions já existentes;
- mantenha validação de distância, estado e cooldown nos sistemas de gameplay;
- registre as ações administrativas em seu sistema de auditoria, se houver;
- não permita que o cliente escolha UserId, role ou parâmetros privilegiados.

## Testes manuais no Studio

1. Abra **View > Output** e inicie **Test > Start** com servidor e cliente.
2. Sem UserId autorizado, confirme que o painel mostra `PLAYER` e só lista comandos pessoais.
3. Adicione seu UserId a `Owners` ou `Admins`, reinicie o teste e confirme que `announce` aparece.
4. Teste valores de velocidade/pulo abaixo e acima dos limites; o servidor deve rejeitar valores inválidos.
5. Aplique os três presets do catálogo e confirme que a aparência muda.
6. Teste pesquisa, filtros, favoritos, histórico, RightShift, minimizar/fechar e botão mobile.
7. Teste em emuladores de celular e resoluções menores.
8. Confira o Output para erros.

## Limitações conhecidas

- Não foi possível executar Roblox Studio neste ambiente; portanto, não afirmo que os testes em runtime foram concluídos.
- O painel não faz integração automática com um anti-cheat preexistente desconhecido.
- Os favoritos e opções de interface não são persistidos entre sessões.
- A seção de comandos substitui a dependência do Infinite Yield por um conjunto próprio e limitado de comandos legítimos para o seu jogo. Não carrega nem reproduz o script de terceiros.
- Ajuste os visuais e permissões ao design e às regras da sua experiência antes de publicar.
