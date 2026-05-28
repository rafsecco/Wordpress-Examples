# Skill: Debugging

## Xdebug

- porta 9003
- start_with_request=yes

## VS Code

launch.json:

pathMappings:
`/var/www/html -> ${workspaceFolder}/site`

## Diagnóstico

Sempre verificar:
- container php ativo
- extensão Xdebug instalada
- VS Code listening
- porta 9003
- pathMappings
