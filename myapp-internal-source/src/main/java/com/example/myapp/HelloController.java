package com.example.myapp;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HelloController {
    @GetMapping("/mapping1")
    public String mapping1() {
        return "This is mapping1 API endpoint being called!";
    }
    
    @GetMapping("/mapping2")
    public String mapping2() {
        return "This is mapping2 API endpoint being called!";
    }
    
    @GetMapping("/mapping3")
    public String mapping3() {
        return "This is mapping3 API endpoint being called!";
    }
    
    @GetMapping("/mapping4")
    public String mapping4() {
        return "This is mapping4 API endpoint being called!";
    }
}
