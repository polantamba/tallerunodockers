package com.polprojects.tallerunodockers.model;

import jakarta.persistence.*;

@Entity
@Table(name = "media")
public class Media {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String titulo;
    private String tipo;
    private Integer anio;
    private Double calificacion;
    private Boolean visto;

    public Media() {}

    public Media(String titulo, String tipo, Integer anio, Double calificacion, Boolean visto) {
        this.titulo = titulo;
        this.tipo = tipo;
        this.anio = anio;
        this.calificacion = calificacion;
        this.visto = visto;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getTitulo() { return titulo; }
    public void setTitulo(String titulo) { this.titulo = titulo; }
    public String getTipo() { return tipo; }
    public void setTipo(String tipo) { this.tipo = tipo; }
    public Integer getAnio() { return anio; }
    public void setAnio(Integer anio) { this.anio = anio; }
    public Double getCalificacion() { return calificacion; }
    public void setCalificacion(Double calificacion) { this.calificacion = calificacion; }
    public Boolean getVisto() { return visto; }
    public void setVisto(Boolean visto) { this.visto = visto; }
}