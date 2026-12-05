package com.gameverse.spring;

import java.math.BigDecimal;

public class AdminVentaReciente {

    private final long id;
    private final String fecha;
    private final int unidades;
    private final BigDecimal total;

    public AdminVentaReciente(long id, String fecha, int unidades, BigDecimal total) {
        this.id = id;
        this.fecha = fecha;
        this.unidades = unidades;
        this.total = total;
    }

    public long getId() {
        return id;
    }

    public String getFecha() {
        return fecha;
    }

    public int getUnidades() {
        return unidades;
    }

    public BigDecimal getTotal() {
        return total;
    }
}
