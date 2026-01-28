# url_access_validator

Validador de acesso a URLs para Dart/Flutter que verifica **acessibilidade real**, 
classifica falhas de rede e **bloqueia sistemas web (HTML)** quando necessário.

Ideal para cenários onde **apenas APIs/serviços backend são permitidos**.

---

## ✨ Funcionalidades

- Verifica acesso HTTP real (`GET` leve)
- Suporte a **IP + porta** e domínio
- Classificação clara de falhas:
  - `dnsFailure`
  - `timeout`
  - `connectionRefused`
  - `sslHandshake`
  - `httpError`
  - `webSystemNotAllowed`
  - `unknown`
- Bloqueio opcional de **sistemas web (HTML)**
- Sem dependência de internet nos testes (usa `HttpServer`)
- Pronto para Flutter e Dart puro

---

## 📦 Instalação

### Package local
```yaml
dependencies:
  url_access_validator:
    path: ../url_access_validator
