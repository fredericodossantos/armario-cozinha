extends AcceptDialog

const COMODOS := {
	"sala": ["da sala", ["sala_varanda", "sala_passa_pratos"]],
	"corredor": ["do corredor", ["corredor"]],
	"varanda": ["da varanda", ["varanda"]],
	"entrada": ["da entrada", ["entrada"]],
	"cozinha": ["da cozinha", ["meio", "janela"]],
	"quarto do fundo": ["do quarto do fundo", ["quarto_fundo"]],
	"quarto em frente a suite": ["do quarto em frente à suíte", ["quarto_frente_suite"]],
	"quarto da suite": ["da suíte", ["quarto_suite"]],
	"quartos": ["dos quartos", ["quarto_fundo", "quarto_frente_suite", "quarto_suite"]],
}
const ACENTOS := {
	"á": "a", "à": "a", "ã": "a", "â": "a", "é": "e", "ê": "e", "í": "i",
	"ó": "o", "ô": "o", "õ": "o", "ú": "u", "ç": "c",
}
const RECONHECIMENTO_WEB := """
(() => {
	const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
	if (!SpeechRecognition || !window.isSecureContext) return null;

	let atual;
	window.armarioReconhecimentoVoz = {
		ouvir(notificar) {
			try {
				const sessao = new SpeechRecognition();
				atual = sessao;
				sessao.lang = "pt-BR";
				sessao.continuous = false;
				sessao.interimResults = false;
				let respondeu = false;
				sessao.onresult = (evento) => {
					respondeu = true;
					if (atual === sessao) notificar("texto", evento.results[0][0].transcript);
				};
				sessao.onerror = () => {
					respondeu = true;
					if (atual === sessao) notificar("erro", "");
				};
				sessao.onend = () => {
					if (atual !== sessao) return;
					atual = null;
					if (!respondeu) notificar("erro", "");
					notificar("fim", "");
				};
				sessao.start();
			} catch (_) {
				atual = null;
				notificar("erro", "");
				notificar("fim", "");
			}
		},
		cancelar() {
			const sessao = atual;
			atual = null;
			if (sessao) sessao.abort();
		},
	};
	return true;
})()
"""

var _comando := RegEx.create_from_string("^(?:alexa )?(acenda|ligue|apague|desligue) (?:a luz|as luzes) (?:da|do|dos) (.+)$")
var _separadores := RegEx.create_from_string("[^a-z0-9]+")
var _aplicar: Callable
var _campo: LineEdit
var _retorno: Label
var _microfone: Button
var _reconhecimento: JavaScriptObject
var _callback_web: JavaScriptObject


func montar(aplicar: Callable) -> void:
	_aplicar = aplicar
	name = "AssistenteLuzes"
	title = "Comando de voz"
	ok_button_text = "Fechar"

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	add_child(coluna)

	var instrucoes := "Digite o comando e toque em Enviar."
	if OS.has_feature("android"):
		instrucoes = "Toque no campo e use o microfone do teclado para ditar, ou digite o comando. Depois, toque em Enviar."
	if OS.has_feature("web"):
		if JavaScriptBridge.eval(RECONHECIMENTO_WEB, true):
			_reconhecimento = JavaScriptBridge.get_interface("armarioReconhecimentoVoz")
		if _reconhecimento != null:
			_callback_web = JavaScriptBridge.create_callback(_receber_voz_web)
			instrucoes = "Toque em Ouvir e fale, ou escreva o comando e toque em Enviar."

	var orientacao := Label.new()
	orientacao.custom_minimum_size.x = 320
	orientacao.text = instrucoes + "\nExemplo: “Alexa, acenda a luz da sala”."
	orientacao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(orientacao)

	var entrada := HBoxContainer.new()
	coluna.add_child(entrada)
	_campo = LineEdit.new()
	_campo.name = "Comando"
	_campo.placeholder_text = "Digite ou dite o comando"
	_campo.accessibility_name = "Comando de iluminação"
	_campo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_campo.custom_minimum_size.y = 44
	_campo.max_length = 160
	_campo.text_submitted.connect(_enviar)
	entrada.add_child(_campo)
	var enviar := Button.new()
	enviar.name = "Enviar"
	enviar.text = "Enviar"
	enviar.pressed.connect(func() -> void: _enviar(_campo.text))
	entrada.add_child(enviar)

	if _reconhecimento != null:
		_microfone = Button.new()
		_microfone.text = "Ouvir"
		_microfone.custom_minimum_size.y = 44
		_microfone.pressed.connect(_ouvir_web)
		coluna.add_child(_microfone)

	_retorno = Label.new()
	_retorno.custom_minimum_size.x = 320
	_retorno.name = "Resultado"
	_retorno.text = "Cômodos: sala, cozinha, entrada, corredor, varanda e quartos."
	_retorno.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(_retorno)
	visibility_changed.connect(_ao_mudar_visibilidade)


func abrir() -> void:
	popup_centered_clamped(Vector2i(545, 260), 0.9)


func _enviar(texto: String) -> void:
	_retorno.text = executar(texto)
	_campo.release_focus()


func executar(texto: String) -> String:
	var normalizado := texto.to_lower()
	for acento: String in ACENTOS:
		normalizado = normalizado.replace(acento, ACENTOS[acento])
	normalizado = _separadores.sub(normalizado, " ", true).strip_edges()
	var leitura := _comando.search(normalizado)
	if leitura == null:
		return "Use um comando como “Alexa, acenda a luz da sala”."
	var nome := leitura.get_string(2).replace("frente da suite", "frente a suite")
	if nome in ["banheiro", "banheiros"] or nome.begins_with("banheiro "):
		return "Os banheiros ficam fora do controle por voz."
	if nome == "suite":
		nome = "quarto da suite"
	if not COMODOS.has(nome):
		return "Cômodo não reconhecido. Para um quarto, diga “quarto do fundo”, “quarto em frente à suíte” ou “suíte”."

	var comodo: Array = COMODOS[nome]
	var acesa := leitura.get_string(1) in ["acenda", "ligue"]
	if not _aplicar.call(comodo[1], acesa):
		return "A iluminação desse cômodo não está disponível."
	return "Luzes %s %s." % [comodo[0], "acesas" if acesa else "apagadas"]


func _ouvir_web() -> void:
	_microfone.disabled = true
	_retorno.text = "Ouvindo um comando…"
	_reconhecimento.ouvir(_callback_web)


func _receber_voz_web(argumentos: Array) -> void:
	if not visible:
		return
	match str(argumentos[0]):
		"texto":
			_campo.text = str(argumentos[1])
			_enviar(_campo.text)
		"erro":
			_retorno.text = "O navegador não reconheceu a fala. Tente novamente ou digite o comando."
		"fim":
			_microfone.disabled = false


func _ao_mudar_visibilidade() -> void:
	if visible:
		return
	_campo.release_focus()
	if _reconhecimento != null:
		_reconhecimento.cancelar()
		_microfone.disabled = false
