package com.gameverse.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public class Promocion {

    private int idPromocion;
    private int idVideojuego;
    private BigDecimal precioPromocional;
    private LocalDateTime fechaInicio;
    private LocalDateTime fechaFin;
    private boolean activo;

    public Promocion() {
    }

    public Promocion(int idVideojuego, BigDecimal precioPromocional,
                     LocalDateTime fechaInicio, LocalDateTime fechaFin) {
        this.idVideojuego = idVideojuego;
        this.precioPromocional = precioPromocional;
        this.fechaInicio = fechaInicio;
        this.fechaFin = fechaFin;
        this.activo = true;
    }

    public boolean estaVigente() {
        LocalDateTime ahora = LocalDateTime.now();

        return activo
                && fechaInicio != null
                && fechaFin != null
                && !ahora.isBefore(fechaInicio)
                && !ahora.isAfter(fechaFin);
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

    public LocalDateTime getFechaInicio() {
        return fechaInicio;
    }

    public void setFechaInicio(LocalDateTime fechaInicio) {
        this.fechaInicio = fechaInicio;
    }

    public LocalDateTime getFechaFin() {
        return fechaFin;
    }

    public void setFechaFin(LocalDateTime fechaFin) {
        this.fechaFin = fechaFin;
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }
}