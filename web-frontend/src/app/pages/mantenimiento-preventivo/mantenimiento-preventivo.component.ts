import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { HttpClient } from '@angular/common/http';
import { FormsModule } from '@angular/forms';
import { environment } from '../../../environments/environment';
import { ChangeDetectorRef } from '@angular/core';

@Component({
  selector: 'app-mantenimiento-preventivo',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './mantenimiento-preventivo.component.html',
  styleUrls: ['./mantenimiento-preventivo.component.scss']
})
export class MantenimientoPreventivoComponent implements OnInit {
  mantenimientos: any[] = [];
  loading = true;
  tallerId = localStorage.getItem('taller_id') || '';
  private API_URL = environment.apiUrl;

  // Modals & form variables
  mostrarModalProgramar = false;
  mostrarModalCompletar = false;
  
  mantenimientoSeleccionado: any = null;
  
  fechaProgramada = '';
  horaProgramada = '';
  detallesMantenimiento = '';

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
    this.cargarMantenimientos();
  }

  cargarMantenimientos(): void {
    this.loading = true;
    this.http.get<any[]>(`${this.API_URL}/mantenimiento-preventivo/taller/${this.tallerId}`)
      .subscribe({
        next: (data) => {
          this.mantenimientos = data || [];
          this.loading = false;
          this.cdr.detectChanges();
        },
        error: (err) => {
          console.error('Error cargando mantenimientos:', err);
          this.loading = false;
        }
      });
  }

  abrirProgramar(mant: any): void {
    this.mantenimientoSeleccionado = mant;
    this.fechaProgramada = mant.fecha_programada || '';
    this.horaProgramada = mant.hora_programada || '';
    this.mostrarModalProgramar = true;
  }

  cerrarProgramar(): void {
    this.mostrarModalProgramar = false;
    this.mantenimientoSeleccionado = null;
    this.fechaProgramada = '';
    this.horaProgramada = '';
  }

  guardarProgramacion(): void {
    if (!this.fechaProgramada || !this.horaProgramada) {
      alert('Ingresa una fecha y hora válidas');
      return;
    }

    const payload = {
      fecha_programada: this.fechaProgramada,
      hora_programada: this.horaProgramada
    };

    this.http.put(`${this.API_URL}/mantenimiento-preventivo/programar/${this.mantenimientoSeleccionado.id}`, payload)
      .subscribe({
        next: () => {
          alert('Cita programada con éxito');
          this.cerrarProgramar();
          this.cargarMantenimientos();
        },
        error: (err) => {
          console.error(err);
          alert('Error al programar la cita');
        }
      });
  }

  abrirCompletar(mant: any): void {
    this.mantenimientoSeleccionado = mant;
    this.detallesMantenimiento = mant.detalles_mantenimiento || '';
    this.mostrarModalCompletar = true;
  }

  cerrarCompletar(): void {
    this.mostrarModalCompletar = false;
    this.mantenimientoSeleccionado = null;
    this.detallesMantenimiento = '';
  }

  guardarCompleto(): void {
    if (!this.detallesMantenimiento.trim()) {
      alert('Describe lo que le hicieron al vehículo');
      return;
    }

    const payload = {
      detalles_mantenimiento: this.detallesMantenimiento
    };

    this.http.put(`${this.API_URL}/mantenimiento-preventivo/completar/${this.mantenimientoSeleccionado.id}`, payload)
      .subscribe({
        next: () => {
          alert('Mantenimiento completado e informe guardado');
          this.cerrarCompletar();
          this.cargarMantenimientos();
        },
        error: (err) => {
          console.error(err);
          alert('Error al completar el mantenimiento');
        }
      });
  }

  getStatusClass(status: string): string {
    const s = status?.toLowerCase();
    if (s === 'solicitado') return 'badge-solicitado';
    if (s === 'programado') return 'badge-programado';
    if (s === 'completado') return 'badge-completado';
    return 'badge-cancelado';
  }
}
