import sys
import os

def get_data_path(filename):
    # Obtener la ruta absoluta del directorio donde esta este script (src)
    script_dir = os.path.dirname(os.path.abspath(__file__))
    # Subir un nivel para llegar a la raiz (cobol-planillas)
    project_root = os.path.dirname(script_dir)
    # Construir la ruta a la carpeta data
    data_path = os.path.join(project_root, 'data', filename)
    return data_path

def write_fixed_maestro():
    # Estructura: ID(5) + NOMBRE(20) + SALARIO(9) + ESTADO(1) = 35 chars
    data = [
        ("00100", "JUAN PEREZ", "000250000", "A"),
        ("00200", "MARIA RODRIGUEZ", "000320000", "A"),
        ("00300", "CARLOS GOMEZ", "000150000", "S"),
        ("00400", "ANA LOPEZ", "000500000", "A"),
        ("00500", "LUIS MARTINEZ", "000280000", "A")
    ]
    
    path = get_data_path('MAESTRO_EMPLEADOS.DAT')
    print(f"Generando: {path}")
    
    with open(path, 'w') as f:
        for pid, nombre, sal, est in data:
            # ljust(20) asegura exactamente 20 caracteres rellenando con espacios
            line = f"{pid}{nombre.ljust(20)}{sal}{est}\n"
            f.write(line)

def write_fixed_novedades():
    # Estructura: ID(5) + TIPO(1) + MONTO(9) = 15 chars
    data = [
        ("00100", "D", "000005000"), # Corregido a 9 digitos
        ("00100", "R", "000001000"),
        ("00200", "D", "000010000"),
        ("00400", "R", "000002000"),
        ("00400", "R", "000000500"),
        ("00999", "D", "000050000")
    ]
    
    path = get_data_path('NOVEDADES_MES.DAT')
    print(f"Generando: {path}")
    
    with open(path, 'w') as f:
        for nid, tipo, monto in data:
            line = f"{nid}{tipo}{monto}\n"
            f.write(line)

if __name__ == "__main__":
    write_fixed_maestro()
    write_fixed_novedades()
    print("Archivos regenerados con longitud exacta.")