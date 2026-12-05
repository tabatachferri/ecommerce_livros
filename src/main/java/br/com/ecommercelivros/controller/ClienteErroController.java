package br.com.ecommercelivros.controller;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.ui.Model;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.dao.DataIntegrityViolationException;

/** Intervenção: conflito concorrente de CPF/e-mail gera mensagem clara em vez de erro interno. */
@ControllerAdvice(assignableTypes = ClienteController.class)
public class ClienteErroController {
    @ExceptionHandler(DataIntegrityViolationException.class)
    @ResponseStatus(HttpStatus.CONFLICT)
    public String conflito(Model model) {
        model.addAttribute("mensagem", "CPF ou e-mail já cadastrado. Consulte os clientes e tente novamente.");
        return "cliente-erro";
    }
}
