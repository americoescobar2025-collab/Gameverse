package com.gameverse.model;

import java.math.BigDecimal;

public class DetallePedido {

    private int idDetalle;
    private int idPedido;
    private int idVideojuego;
    private int cantidad;
    private BigDecimal precioUnitario = BigDecimal.ZERO;
    private BigDecimal subtotal = BigDecimal.ZERO;

    public DetallePedido() {
    }

    public DetallePedido(int idVideojuego, int cantidad,
                         BigDecimal precioUnitario) {

        this.idVideojuego = idVideojuego;
        this.cantidad = cantidad;
        this.precioUnitario = precioUnitario != null
                ? precioUnitario
                : BigDecimal.ZERO;

        calcularSubtotal();
    }

    public void calcularSubtotal() {

        if (precioUnitario == null || cantidad <= 0) {
            subtotal = BigDecimal.ZERO;
            return;
        }

        subtotal = precioUnitario.multiply(
                BigDecimal.valueOf(cantidad)
        );
    }

    public int getIdDetalle() {
        return idDetalle;
    }

    public void setIdDetalle(int idDetalle) {
        this.idDetalle = idDetalle;
    }

    public int getIdPedido() {
        return idPedido;
    }

    public void setIdPedido(int idPedido) {
        this.idPedido = idPedido;
    }

    public int getIdVideojuego() {
        return idVideojuego;
    }

    public void setIdVideojuego(int idVideojuego) {
        this.idVideojuego = idVideojuego;
    }

    public int getCantidad() {
        return cantidad;
    }

    public void setCantidad(int cantidad) {
        this.cantidad = cantidad;
        calcularSubtotal();
    }

    public BigDecimal getPrecioUnitario() {
        return precioUnitario;
    }

    public void setPrecioUnitario(BigDecimal precioUnitario) {
        this.precioUnitario = precioUnitario != null
                ? precioUnitario
                : BigDecimal.ZERO;

        calcularSubtotal();
    }

    public BigDecimal getSubtotal() {
        return subtotal;
    }

    public void setSubtotal(BigDecimal subtotal) {
        this.subtotal = subtotal != null
                ? subtotal
                : BigDecimal.ZERO;
    }
}