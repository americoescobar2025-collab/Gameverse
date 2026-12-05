package com.gameverse.spring;

import java.math.BigDecimal;

public class AdminJuegoMasVendido {

    private final String titulo;
    private final int unidades;
    private final BigDecimal ingresos;

    public AdminJuegoMasVendido(String titulo, int unidades, BigDecimal ingresos) {
        this.titulo = titulo;
        this.unidades = unidades;
        this.ingresos = ingresos;
    }

    public String getTitulo() {
        return titulo;
    }

    public int getUnidades() {
        return unidades;
    }

    public BigDecimal getIngresos() {
        return ingresos;
    }
}
