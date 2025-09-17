package mg.itu.gestionEntreprise.controller;



import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.ModelAndView;


import java.util.List;

@Controller
public class TestController {

    @GetMapping("/")
    public String index() {
        return "test";
    }

}
