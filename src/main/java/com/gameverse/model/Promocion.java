package com.gameverse.model;

import java.math.BigDecimal;

public class Promocion {

    private int idPromocion;
    private int idVideojuego;
    private BigDecimal precioPromocional;
    private boolean activo;

    public Promocion() {
    }

    public Promocion(int idVideojuego, BigDecimal precioPromocional) {
        this.idVideojuego = idVideojuego;
        this.precioPromocional = precioPromocional;
        this.activo = true;
    }

    public boolean estaVigente() {
        return activo;
    }

    public int getIdPromocion() {
        return idPromocion;
    }

    public void setIdPromocion(int idPromocion) {
        this.idPromocion = idPromocion;
    }

    public int getIdVideojuego() {
        return idVideojuego;
    }

    public void setIdVideojuego(int idVideojuego) {
        this.idVideojuego = idVideojuego;
    }

    public BigDecimal getPrecioPromocional() {
        return precioPromocional;
    }

    public void setPrecioPromocional(BigDecimal precioPromocional) {
        this.precioPromocional = precioPromocional;
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }
}