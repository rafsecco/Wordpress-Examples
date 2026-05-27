# Skill: WordPress Theme Development

## Objetivo

Desenvolver temas WordPress modernos e compatíveis com Bedrock.

## Regras

- Nunca editar core WordPress
- Usar hooks/actions/filters
- Sanitizar inputs
- Escapar outputs
- Evitar lógica de negócio em templates

## Estrutura recomendada

- functions.php leve
- lógica em classes
- templates separados
- assets organizados

## Segurança

Sempre usar:
- wp_nonce_field
- sanitize_text_field
- esc_html
- esc_url

## Performance

- evitar queries repetidas
- usar transients quando necessário
- evitar plugins desnecessários
