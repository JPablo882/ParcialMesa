import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { HttpClient } from '@angular/common/http';
import { FormsModule } from '@angular/forms';
import { environment } from '../../../environments/environment';
import { ChangeDetectorRef } from '@angular/core';

@Component({
  selector: 'app-repuestos',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './repuestos.component.html',
  styleUrls: ['./repuestos.component.scss']
})
export class RepuestosComponent implements OnInit {
  repuestos: any[] = [];
  loading = true;
  tallerId = localStorage.getItem('taller_id') || '';
  private API_URL = environment.apiUrl;

  // Form: Nuevo Repuesto
  nombreNuevo = '';
  precioNuevo = 0;
  stockNuevo = 0;

  // Form: Asignar Repuesto a Vehículo
  placaVehiculo = '';
  repuestoSeleccionadoId = '';
  cantidadUsar = 1;

  constructor(
    private http: HttpClient,
    private cdr: ChangeDetectorRef
  ) {}

  ngOnInit(): void {
    if (!this.tallerId) {
      alert('No se detectó un taller asociado a esta sesión. Por favor inicia sesión nuevamente.');
      this.loading = false;
      return;
    }
    this.cargarRepuestos();
  }

  cargarRepuestos(): void {
    this.loading = true;
    this.http.get<any[]>(`${this.API_URL}/taller/${this.tallerId}/repuestos`)
      .subscribe({
        next: (data) => {
          this.repuestos = data || [];
          this.loading = false;
          this.cdr.detectChanges();
        },
        error: (err) => {
          console.error('Error cargando repuestos:', err);
          this.loading = false;
        }
      });
  }

  registrarRepuesto(): void {
    if (!this.nombreNuevo.trim() || this.precioNuevo <= 0 || this.stockNuevo < 0) {
      alert('Completa los campos con valores válidos (el precio debe ser mayor a 0).');
      return;
    }

    const payload = {
      taller_id: this.tallerId,
      nombre: this.nombreNuevo.trim(),
      precio: this.precioNuevo,
      stock: this.stockNuevo
    };

    this.http.post(`${this.API_URL}/taller/repuestos`, payload)
      .subscribe({
        next: () => {
          alert('Repuesto agregado al almacén correctamente');
          this.nombreNuevo = '';
          this.precioNuevo = 0;
          this.stockNuevo = 0;
          this.cargarRepuestos();
        },
        error: (err) => {
          console.error(err);
          alert('Error al registrar el repuesto');
        }
      });
  }

  asignarRepuesto(): void {
    if (!this.placaVehiculo.trim()) {
      alert('Ingresa la placa del vehículo');
      return;
    }
    if (!this.repuestoSeleccionadoId) {
      alert('Selecciona un repuesto de la lista');
      return;
    }
    if (this.cantidadUsar <= 0) {
      alert('La cantidad debe ser mayor a 0');
      return;
    }

    const payload = {
      taller_id: this.tallerId,
      vehiculo_placa: this.placaVehiculo.trim().toUpperCase(),
      repuesto_id: this.repuestoSeleccionadoId,
      cantidad: this.cantidadUsar
    };

    this.http.post(`${this.API_URL}/mantenimiento-preventivo/usar-repuesto`, payload)
      .subscribe({
        next: (res: any) => {
          alert(res.message || 'Repuesto asignado con éxito al vehículo');
          this.placaVehiculo = '';
          this.repuestoSeleccionadoId = '';
          this.cantidadUsar = 1;
          this.cargarRepuestos();
        },
        error: (err) => {
          console.error(err);
          const errorMsg = err.error?.detail || 'Error al asignar el repuesto. Asegúrate de que el vehículo tenga un mantenimiento preventivo activo.';
          alert(errorMsg);
        }
      });
  }
}
