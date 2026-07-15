import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { HttpClient } from '@angular/common/http';
import { FormsModule } from '@angular/forms';
import { environment } from '../../../environments/environment';
import { ChangeDetectorRef } from '@angular/core';

@Component({
  selector: 'app-seguros',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './seguros.component.html',
  styleUrls: ['./seguros.component.scss']
})
export class SegurosComponent implements OnInit {
  seguros: any[] = [];
  loading = true;
  private API_URL = environment.apiUrl;

  // Form: Nuevo Seguro
  nombreCliente = '';
  carnet = '';
  cuotaMensual = 0;

  constructor(
    private http: HttpClient,
    private cdr: ChangeDetectorRef
  ) {}

  ngOnInit(): void {
    this.cargarSeguros();
  }

  cargarSeguros(): void {
    this.loading = true;
    this.http.get<any[]>(`${this.API_URL}/seguros`)
      .subscribe({
        next: (data) => {
          this.seguros = data || [];
          this.loading = false;
          this.cdr.detectChanges();
        },
        error: (err) => {
          console.error('Error cargando seguros:', err);
          this.loading = false;
        }
      });
  }

  registrarSeguro(): void {
    if (!this.nombreCliente.trim() || !this.carnet.trim() || this.cuotaMensual <= 0) {
      alert('Completa todos los campos con valores válidos (la cuota mensual debe ser mayor a 0).');
      return;
    }

    const payload = {
      nombre_cliente: this.nombreCliente.trim(),
      carnet: this.carnet.trim().toUpperCase(),
      cuota_mensual: this.cuotaMensual
    };

    this.http.post(`${this.API_URL}/seguros`, payload)
      .subscribe({
        next: () => {
          alert('Seguro registrado correctamente');
          this.nombreCliente = '';
          this.carnet = '';
          this.cuotaMensual = 0;
          this.cargarSeguros();
        },
        error: (err) => {
          console.error(err);
          const errorMsg = err.error?.detail || 'Error al registrar el seguro.';
          alert(errorMsg);
        }
      });
  }
}
