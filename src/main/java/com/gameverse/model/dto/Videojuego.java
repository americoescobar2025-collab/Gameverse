package com.gameverse.model.dto;

import java.io.Serializable;

public class Videojuego implements Serializable {
    private int id;
    private String titulo;
    private String descripcion;
    private double precio;
    private int stock;
    private String plataforma;
    private String imagenUrl;
    private String categoria;
    private Categoria categoriaObjeto;

    public Videojuego() {}

    public Videojuego(int id, String titulo, String descripcion, double precio, int stock, String imagenUrl, String categoria) {
        this.id = id;
        this.titulo = titulo;
        this.descripcion = descripcion;
        this.precio = precio;
        this.stock = stock;
        this.imagenUrl = imagenUrl;
        this.categoria = categoria;
    }
    // Constructor que permite trabajar directamente con el objeto Categoria
    public Videojuego(int id, String titulo, String descripcion, double precio,
                      int stock, String imagenUrl, Categoria categoriaObjeto) {
        this.id = id;
        this.titulo = titulo;
        this.descripcion = descripcion;
        this.precio = precio;
        this.stock = stock;
        this.imagenUrl = imagenUrl;
        this.categoriaObjeto = categoriaObjeto;
    }
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getTitulo() { return titulo; }
    public void setTitulo(String titulo) { this.titulo = titulo; }
    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }
    public double getPrecio() { return precio; }
    public void setPrecio(double precio) { this.precio = precio; }
    public int getStock() { return stock; }
    public void setStock(int stock) { this.stock = stock; }
    public String getPlataforma() { return plataforma; }
    public void setPlataforma(String plataforma) { this.plataforma = plataforma; }
    public String getImagenUrl() { return imagenUrl; }
    public void setImagenUrl(String imagenUrl) { this.imagenUrl = imagenUrl; }
    public String getCategoria() { return categoria; }
    public void setCategoria(String categoria) { this.categoria = categoria; }
    // Relación entre el videojuego y su categoría
  public Categoria getCategoriaObjeto() {
              return categoriaObjeto;
          }

  public void setCategoriaObjeto(Categoria categoriaObjeto) {
              this.categoriaObjeto = categoriaObjeto;
          }

  }
