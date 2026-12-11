# Escopo fiscal e comercial — 2027
Atualização de requisitos de 11/12/2026. A implementação inicial captura o perfil declarado, não concede enquadramento, inscrição, autorização ou cálculo fiscal.

## Perfis
- Pessoa física/autônoma; nanoempreendedor; pessoa física inscrita no CNPJ; MEI; empresa (Simples, Presumido, Real); perfil a confirmar. Não inferir perfil por profissão ou documento.
- Nanoempreendedor: art. 26, IV, LC 214/2025, conforme texto vigente; receita inferior a 50% do teto MEI e demais condições; não confundir com regime MEI ou pessoa jurídica. Avaliar regras específicas por atividade e período.
- Pessoa física contribuinte/responsável IBS/CBS: novas obrigações cadastrais/documentais a partir de 01/01/2027 nas hipóteses legais; inscrição não transforma pessoa física em pessoa jurídica.
- Aceitar CNPJ numérico e alfanumérico (novas inscrições desde julho de 2026), CPF e cadastro sem documento fiscal quando permitido para gestão.
- Usuários sem habilitação podem controlar receitas/despesas e registrar vendas reais, sem emissão fiscal indevida; apresentar recibo/comprovante não fiscal quando aplicável. Diferenciar NFS-e (serviços) de NF-e/NFC-e/NFF (mercadorias, conforme autorização e UF).
- Segmentar por tipos de operação, não por lista fechada de profissões. Comércio ambulante, alimentação, serviços, comércio, entregas, rural e outras atividades com descrição livre.
- Regras tributárias versionadas por vigência, município/UF quando relevantes, natureza da operação, regime, atividade e fonte; validação por contador e provedor. Não assumir todas as atividades autorizadas nem imputar tributos via IA. Registrar trilha de auditoria e revisão.
- Nenhuma carga inicial de clientes, produtos, vendas, notas, indicadores ou transações fictícias. Estados vazios e falha de conexão distintos; testes isolados, sem dados em produção.
- Proposta do plano único: R$ 59,90/mês com IA inclusa e funções pertinentes ao perfil, avaliar custos/API/volume antes de ativar cobrança. Nenhuma alteração de cobrança neste requisito.

## Fontes oficiais de referência
- https://www.gov.br/receitafederal/pt-br/acesso-a-informacao/acoes-e-programas/programas-e-atividades/cnpj-da-pessoa-fisica/cnpj-da-pessoa-fisica/
- https://www.planalto.gov.br/ccivil_03/leis/lcp/lcp214compilado.htm
- https://www.gov.br/receitafederal/pt-br/acesso-a-informacao/acoes-e-programas/reforma-tributaria-do-consumo/orientacoes-da-reforma-tributaria/cronograma
- https://www.gov.br/fazenda/pt-br/assuntos/noticias/2026/agosto/cgsn-atualiza-regras-do-simples-nacional-para-adequacao-a-reforma-tributaria-do-consumo
- https://www.gov.br/receitafederal/pt-br/assuntos/noticias/carrossel/cnpj-tera-letras-e-numeros-a-partir-de-julho-de-2026

## Bloqueios de emissão
Provedor fiscal e credenciais reais, adesão/autorizações do emissor, classificação de operação e regra oficial vigente, homologação e revisão de segurança. Não usar valores simulados como imposto confirmado nem retornar sucesso fiscal sem protocolo do provedor.
