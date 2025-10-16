# E-commerce Backend com Supabase

Este projeto é um exemplo de backend para uma aplicação de e-commerce construído utilizando Supabase. Ele demonstra como estruturar um banco de dados, implementar segurança com Row Level Security (RLS), e criar funcionalidades serverless com Edge Functions.

## Arquitetura do Banco de Dados

O banco de dados foi projetado para suportar as operações básicas de um e-commerce, incluindo o gerenciamento de clientes, produtos, e pedidos. A estrutura é definida através de migrations SQL, garantindo um versionamento e uma evolução consistentes do schema.

### Tabelas Principais

- **`customers`**: Armazena os dados dos clientes, com uma referência ao sistema de autenticação do Supabase (`auth.users`), vinculando cada cliente a um usuário autenticado.
- **`products`**: Contém os detalhes dos produtos, como nome, descrição, preço, e estoque.
- **`orders`**: Registra os pedidos dos clientes, incluindo o status do pedido (ex: `pending`, `paid`, `shipped`) e o valor total.
- **`order_items`**: Tabela de junção que detalha os produtos contidos em cada pedido, com a quantidade e o preço unitário.

### Triggers e Funções

- **`trigger_set_timestamp`**: Um trigger genérico que atualiza o campo `updated_at` automaticamente sempre que um registro é modificado, garantindo a rastreabilidade das alterações.
- **`calculate_order_total` e `trg_update_order_total`**: Uma função e um trigger que trabalham em conjunto para manter o campo `total` da tabela `orders` sempre atualizado. O total é recalculado automaticamente sempre que um item é adicionado, removido ou alterado em um pedido.

### Views

- **`order_summary`**: Uma view que simplifica a consulta de pedidos, fornecendo um resumo com informações do cliente e a contagem de itens por pedido.
- **`order_details`**: Oferece uma visão detalhada de cada pedido, juntando informações do pedido, dos itens e dos produtos, facilitando a exibição de detalhes completos de um pedido.

## Row Level Security (RLS)

A segurança dos dados é uma prioridade neste projeto, e o RLS do Supabase é utilizado para garantir que os usuários só possam acessar e manipular os dados que lhes pertencem.

- **`customers`**: Usuários só podem visualizar e editar suas próprias informações.
- **`orders` e `order_items`**: As políticas de RLS garantem que um usuário só possa criar, visualizar, e gerenciar seus próprios pedidos e os itens contidos neles.
- **`products`**: A tabela de produtos permite leitura pública para produtos ativos (`active = true`), mas apenas usuários com a role `admin` podem realizar operações de escrita (criar, atualizar, deletar), demonstrando um controle de acesso baseado em papéis.

## Edge Functions

As Edge Functions do Supabase são utilizadas para implementar lógicas de negócio que rodam no servidor, próximas ao banco de dados, proporcionando baixa latência e escalabilidade.

- **`export-customer-orders`**: Uma função que permite a um usuário autenticado exportar seus pedidos em formato CSV. A função respeita as políticas de RLS, garantindo que apenas os dados do próprio usuário sejam expostos.
- **`send-order-confirmation-email`**: Disparada após a criação de um pedido, esta função envia um e-mail de confirmação para o cliente. Ela utiliza a API do SendGrid para o envio dos e-mails e demonstra como integrar serviços de terceiros de forma segura.
- **`health-check`**: Uma função simples para verificar a saúde e a disponibilidade do ambiente de Edge Functions.
