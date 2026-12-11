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

## Revisão das duas referências recebidas em 11/12/2026
Os arquivos "Documentação — Split Payment (Piraci Oliveira)" e "Escopo v1 — Sistema Split Payment 2027" são referência editorial e de produto, não fonte normativa. O primeiro explicita que é síntese de vídeos sem transcrição literal e que as previsões mudaram. O segundo foi ampliado para pessoas físicas, nanoempreendedores, MEI e empresas, conforme direção do produto.

| Requisito | Correção / decisão |
|---|---|
| Split obrigatório em janeiro de 2027 (ou promessa de ausência até 2028) | Não fixar datas universais com base em vídeos; LC 214, arts. 31–35, prevê regulamentação gradual. Comunicado RFB de 30/09/2026 indica testes controlados com PSPs a partir de 15/10/2026. |
| RAD ativado pela desconfiança do fornecedor | Art. 36: possibilidade para adquirente no regime regular quando o pagamento não admite segregação; observar condições e autorização, não é gatilho subjetivo. |
| Crédito automático na emissão ou no pagamento | Registrar documento, extinção do débito, status de crédito e regra vigente separadamente. Não conceder crédito apenas porque existe XML ou pagamento. |
| IBS/CBS obrigatórios para toda nota em 01/08/2026 | Cronograma escalonado por documento, categoria e regime; Ato Conjunto 4/2026 alterado pelo 7/2026. |
| Prazos fixos de apuração 15/30 | Não universalizar: calendário por perfil/período, apuração assistida e ajustes; conferir Decreto 12.955 e atos vigentes. |
| Crédito presumido de estoques | Elegibilidade legal, inventário real de abertura em 01/01/2027, documentação, histórico de créditos, conferência profissional. Não atribuir crédito genérico por setor. |
| Simulador híbrido | Comparar apenas dados informados e regras versionadas, com hipótese identificada; não recomendar mudança automaticamente. Bloqueado até validação técnico-contábil. |
| API RAD/CBS | Documentação assíncrona real; consultas incrementais, autorização por contribuinte/procurador, token OAuth2, consulta de situação e download. Não confiar em webhook sem assinatura: usar sinal como notificação, verificar pelo endpoint autenticado. Confirmar disponibilidade por operação e ambiente antes de ativação. |
| Vendas parceladas | Separar fato gerador, vencimento e liquidação de cada parcela; art. 34 prevê segregação proporcional na liquidação quando aplicável. Não presumir que pagamento extingue todo débito. |

### Fontes verificadas nesta revisão
- law: https://www.planalto.gov.br/ccivil_03/leis/lcp/lcp214compilado.htm
- schedule: https://www.gov.br/receitafederal/pt-br/acesso-a-informacao/acoes-e-programas/reforma-tributaria-do-consumo/orientacoes-da-reforma-tributaria/cronograma
- person: https://www.gov.br/receitafederal/pt-br/acesso-a-informacao/acoes-e-programas/programas-e-atividades/cnpj-da-pessoa-fisica/cnpj-da-pessoa-fisica/
- mei: https://www.gov.br/fazenda/pt-br/assuntos/noticias/2026/agosto/cgsn-atualiza-regras-do-simples-nacional-para-adequacao-a-reforma-tributaria-do-consumo
- cbs: https://docs.receitafederal.gov.br/apuracao-cbs/
- pilot: https://www.gov.br/receitafederal/pt-br/assuntos/noticias/2026/setembro/comunicado-5
- assessment: https://www.gov.br/secom/pt-br/acompanhe-a-secom/noticias/2026/11/reforma-tributaria-entenda-as-regras-que-passam-a-valer-a-partir-de-2027-3/
- stock: https://www.gov.br/sped/pt-br/assuntos/escrituracoes-digitais/efd-contribuicoes/documentos-tecnicos/nota-tecnica-013_2026-alteracoes-efd-contribuicoes-para-rtc-2027.pdf
- rad: https://www.gov.br/receitafederal/pt-br/assuntos/noticias/2026/novembro/virando-a-chave-para-a-reforma-tributaria-api-para-emissao-do-rad-ja-esta-disponivel

### Estado implementado e critérios
O menu Tributos solicita ao backend o guia fiscal versão 2026-12-11.1 conforme perfil declarado. O retorno é somente orientação e fontes. Sem seed, dados fictícios, cálculo, emissão, pagamento ou alteração de regime. Requer conexão real ao BFF e Parse; sem conexão, exibirá erro recuperável, não informação operacional inventada.
Antes de disponibilizar a apuração: catálogo imutável de regras com publicação/revogação/vigência e jurisdição; classificação da operação; credenciais e outorga por empresa; sincronização incremental com cursor; autorização e trilha de auditoria; verificação contábil e testes de homologação. O split depende de PSP habilitado; RAD e DARF dependem de serviço autorizado. Nenhuma função de transmissão ou pagamento é habilitada neste incremento.


## Referência complementar recebida em 11/12/2026

O arquivo “Reforma Tributária 2027” foi recebido como material de pesquisa e visão de produto. Ele amplia a cobertura para perfis e regimes, cronograma, documentos fiscais, CBS/IBS, Simples/MEI, regimes diferenciados, crédito, split payment e RAD. O próprio material declara limitações: algumas normas não foram lidas integralmente, há dados secundários e interpretações atribuídas a criadores, e existem pontos pendentes de confirmação.

**Uso no produto:** não copiar para código alíquotas, datas, limites ou obrigações que o próprio documento classifica como secundários/pendentes. Cada regra implementável deve apontar para ato primário vigente, jurisdição, perfil e intervalo de vigência, com revisão técnica-contábil. Enquanto essa validação não existir, a tela permanece informativa e não confirma imposto, crédito, enquadramento, emissão, apuração ou pagamento. A regra de não criar dados fictícios permanece.

**Limite da referência:** o arquivo separado `fontes-reforma-2027.json` mencionado no texto não foi anexado junto com o documento; a contagem de fontes declarada nele não foi auditada neste incremento.
