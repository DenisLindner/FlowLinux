# FlowLinux

**Ditado por voz com IA para Linux.** Segure uma tecla, fale e solte: o texto aparece limpo, pontuado e no tom certo onde estiver o cursor, em qualquer app.

Inspirado no [Wispr Flow](https://wisprflow.ai), que não tem versão para Linux. Feito para o Linux Mint (Cinnamon) e outras distros com X11.

![Pílula de gravação: ditado, mãos-livres, modo comando e processando](docs/overlay.png)

## Funcionalidades

- **Funciona em qualquer app:** navegador, editor, chat, e-mail e terminal.
- **Rápido:** cerca de 0,6 s entre soltar a tecla e o texto aparecer.
- **Limpeza com IA:**
  - tira vícios de fala ("é...", "tipo", "né", "hum") e repetições;
  - entende correções no meio da fala: *"marca pra terça, não, quarta"* vira *"Marca pra quarta."*;
  - corrige pontuação, acentos e maiúsculas;
  - monta listas;
  - aplica comandos falados ("vírgula", "novo parágrafo");
  - nunca responde ao que você ditou: uma pergunta ditada continua sendo uma pergunta.
- **Tom por app:** casual no WhatsApp, Slack e Discord; formal no Gmail e Thunderbird; técnico no VS Code. Tudo configurável.
- **Modo comando:** selecione um texto e diga o que fazer com ele ("traduz pro inglês", "deixa mais formal", "resume em tópicos").
- **Mãos-livres:** para ditados longos, sem precisar segurar a tecla.
- **Dicionário:** nomes próprios e jargões escritos do seu jeito.
- **Snippets:** diga *"meu email"* e ele cola o seu e-mail completo.
- **Histórico** de tudo que foi ditado, e a opção de colar de novo a última transcrição.
- **Pílula animada** na parte de baixo da tela, que reage à sua voz e ignora o ruído do ambiente.

## Como usar

| Ação | Como |
|---|---|
| Ditar | Segure **Ctrl direito**, fale e solte |
| Mãos-livres | Toque **duas vezes** em Ctrl direito, fale e toque **uma vez** para terminar |
| Modo comando | Selecione um texto, segure **Shift + Ctrl direito** e diga a instrução. O texto selecionado é substituído. Sem nada selecionado, ele escreve o que você pedir |
| Cancelar | **Esc** durante a gravação |
| Colar de novo | Ícone da bandeja → *Colar última transcrição* |

Cores da pílula:
- **Barras brancas:** ditado.
- **Barras roxas:** modo comando.
- **Bolinha vermelha:** mãos-livres.
- **Onda percorrendo as barras:** a IA está processando.

O Ctrl direito continua funcionando nos seus atalhos: se outra tecla for apertada junto (Ctrl+C, por exemplo), a gravação é cancelada.

## Requisitos

- Linux com sessão **X11** (padrão no Linux Mint Cinnamon)
- Python 3.10+ com `python3-venv` e `python3-gi` (já vêm no Mint)
- `libportaudio2` para o microfone (`sudo apt install libportaudio2`, se faltar)
- Uma chave de API gratuita da [Groq](https://console.groq.com/keys)

## Instalação

```bash
git clone https://github.com/DenisLindner/FlowLinux.git
cd FlowLinux
./install.sh
```

O instalador:
- cria um ambiente Python em `.venv`;
- adiciona o **FlowLinux** ao menu de aplicativos;
- configura o app para abrir sozinho quando você entra no sistema.

Depois:

1. Abra o FlowLinux pelo menu. Isso cria o arquivo `~/.config/flowlinux/config.json`.
2. Cole sua chave da Groq em `"groq_api_key"`. Outra opção é definir a variável de ambiente `GROQ_API_KEY`.
3. Pronto. Não precisa reiniciar.

## Configuração

Arquivo: `~/.config/flowlinux/config.json`. As mudanças valem a partir do próximo ditado. A exceção é `hotkey`, que só muda depois de reiniciar o app.

```jsonc
{
  "groq_api_key": "gsk_...",
  "language": "pt",                 // "pt", "en"... ou "" para detectar sozinho
  "hotkey": "ctrl_r",               // ctrl_r, alt_r, f9... (nomes de pynput.keyboard.Key)
  "stt_model": "whisper-large-v3-turbo",
  "llm_model": "qwen/qwen3.8-27b",
  "llm_options": {"reasoning_effort": "none"},
  "cleanup": true,                  // false = cola a transcrição crua
  "sounds": true,
  "dictionary": ["Wispr Flow", "Groq", "Linux Mint"],
  "snippets": {"meu email": "seu.email@exemplo.com"},
  "default_style": "natural e neutro",
  "app_styles": {                   // trecho do nome ou título da janela → tom
    "whatsapp": "casual, mensagens curtas",
    "gmail": "formal, como um e-mail",
    "code": "técnico, preserve termos de programação"
  }
}
```

O histórico fica em `~/.local/share/flowlinux/history.jsonl`.

## Como funciona

```
segura a tecla ─► grava o microfone (16 kHz)
solta a tecla  ─► Whisper large-v3-turbo (Groq) ─► transcrição crua
               ─► LLM (Groq) limpa o texto, com o tom do app em foco e o seu dicionário
               ─► aplica os snippets
               ─► coloca no clipboard, simula Ctrl+V (Ctrl+Shift+V em terminais)
                  e restaura o clipboard anterior
```

O app inteiro é um único arquivo: `flow.py`.

| Parte | Biblioteca |
|---|---|
| Atalho global | `pynput` |
| Áudio | `sounddevice` |
| Pílula e ícone da bandeja | GTK 3 + Cairo |
| Janela em foco | `python-xlib` |

## Solução de problemas

- **Nada acontece ao segurar a tecla:** confira se a sessão é X11 com `echo $XDG_SESSION_TYPE`. No Wayland, o atalho global e a colagem não funcionam.
- **Aparece um erro da Groq:** confira a chave. Se aparecer *model not found*, a Groq desativou o modelo: troque `llm_model` por outro de https://console.groq.com/docs/models.
- **As barras se mexem sem você falar, ou não se mexem com a sua voz:** ajuste `GATE_DB` (sensibilidade) na classe `Recorder` do `flow.py`.
- **Para ver os erros:** rode `.venv/bin/python flow.py` no terminal.

## Desinstalar

```bash
rm ~/.local/share/applications/flowlinux.desktop ~/.config/autostart/flowlinux.desktop
rm -r ~/.config/flowlinux ~/.local/share/flowlinux
```

Depois apague a pasta do projeto.

## Privacidade

O áudio e o texto são enviados para a API da Groq para transcrição e limpeza, assim como o Wispr Flow também processa na nuvem. Nada é enviado fora dos momentos em que você está gravando. A chave e o histórico ficam só no seu computador.

## Licença

[MIT](LICENSE)
