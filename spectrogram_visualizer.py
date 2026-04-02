"""
Spek-style Spectrogram Visualizer using Plotly
Generates high-resolution spectrograms matching the exact style of Spek audio analyzer
"""

import numpy as np
import scipy.signal as signal
from scipy.io import wavfile
import plotly.graph_objects as go
import plotly.express as px
from pathlib import Path

def generate_sweep_audio(duration=60, sr=44100):
    """Generate a frequency sweep audio for demo"""
    t = np.linspace(0, duration, int(sr * duration))
    # Sweep from 20 Hz to 20 kHz
    f_start, f_end = 20, 20000
    frequency = f_start + (f_end - f_start) * t / duration
    phase = 2 * np.pi * np.cumsum(frequency) / sr
    audio = 0.7 * np.sin(phase)
    return audio, sr

def load_audio(file_path, sr=None):
    """Load WAV file"""
    try:
        sr_orig, audio = wavfile.read(file_path)
        if sr is None:
            sr = sr_orig
        if len(audio.shape) > 1:
            audio = np.mean(audio, axis=1)  # Convert to mono if stereo
        if sr != sr_orig:
            # Resample if needed
            num_samples = int(len(audio) * sr / sr_orig)
            audio = signal.resample(audio, num_samples)
        # Normalize
        max_val = np.max(np.abs(audio))
        if max_val > 0:
            audio = audio / max_val * 0.7
        return audio, sr
    except Exception as e:
        print(f"Error loading {file_path}: {e}. Using generated sweep instead.")
        return generate_sweep_audio(duration=60, sr=44100)

def compute_spectrogram(audio, sr, n_fft=2048, hop_length=512):
    """Compute mel spectrogram using STFT"""
    # Compute STFT
    stft = signal.stft(audio, fs=sr, nperseg=n_fft, noverlap=n_fft-hop_length)
    freqs = stft[0]
    times = stft[1]
    magnitude = np.abs(stft[2])
    
    # Convert to dB scale
    spec_db = 20 * np.log10(magnitude + 1e-9)
    spec_db = np.maximum(spec_db, spec_db.max() - 120)  # Limit dynamic range to 120dB
    
    # Normalize to 0-1 for color mapping
    spec_normalized = (spec_db - spec_db.min()) / (spec_db.max() - spec_db.min())
    
    return spec_normalized, freqs, times, sr

def create_spek_colorscale():
    """Create Spek-style heat colorscale: black -> blue -> cyan -> green -> yellow -> red -> white"""
    return [
        [0.0, '#000000'],    # Black (lowest)
        [0.15, '#1a0054'],   # Dark blue
        [0.25, '#0033ff'],   # Blue
        [0.35, '#00ccff'],   # Cyan
        [0.45, '#00ff00'],   # Green
        [0.55, '#ffff00'],   # Yellow
        [0.70, '#ff6600'],   # Orange-red
        [0.85, '#ff0000'],   # Red
        [1.0, '#ffffff']     # White (highest)
    ]

def plot_spek_spectrogram(audio_file=None, title_text=None):
    """
    Create Spek-style spectrogram visualization
    """
    # Load or generate audio
    if audio_file and Path(audio_file).exists():
        print(f"Loading audio from: {audio_file}")
        audio, sr = load_audio(audio_file)
        channels = 2  # Assume stereo, will be converted to mono
        bit_depth = 16  # Assume 16-bit
        info_str = f"{Path(audio_file).stem} - {sr/1000:.1f} kHz, {bit_depth} bit, {channels} ch"
    else:
        print("Generating sweep audio for demo...")
        audio, sr = generate_sweep_audio(duration=60, sr=44100)
        channels = 2
        bit_depth = 16
        info_str = f"Demo Sweep - {sr/1000:.1f} kHz, {bit_depth} bit, {channels} ch"
    
    # Compute spectrogram
    print(f"Computing spectrogram (sr={sr}, audio_length={len(audio)/sr:.1f}s)...")
    spec, freqs, times, sr_out = compute_spectrogram(audio, sr, n_fft=2048, hop_length=512)
    
    # Filter frequencies up to 22 kHz for display
    max_freq_display = min(sr_out / 2, 22000)
    freq_mask = freqs <= max_freq_display
    spec_display = spec[:freq_mask.sum(), :]
    freqs_display = freqs[freq_mask]
    
    # Create figure with Plotly
    fig = go.Figure()
    
    fig.add_trace(go.Heatmap(
        z=spec_display,
        x=times,
        y=freqs_display / 1000,  # Convert to kHz
        colorscale=create_spek_colorscale(),
        showscale=True,
        colorbar=dict(
            title=dict(text="dB", font=dict(size=12, color='white')),
            thickness=20,
            len=0.7,
            x=1.02,
            tickfont=dict(size=11, color='white'),
            bgcolor='rgba(0,0,0,0.5)',
        ),
        hovertemplate='<b>Time:</b> %{x:.2f}s<br><b>Freq:</b> %{y:.2f}kHz<br><extra></extra>',
    ))
    
    # Define Y-axis frequency labels (matching Spek)
    freq_labels = [20, 50, 100, 200, 500, 1000, 2000, 5000, 10000, 15000, 20000]
    freq_labels_display = [f for f in freq_labels if f <= max_freq_display]
    
    # Update layout to match Spek exactly
    fig.update_layout(
        title=dict(
            text=f"<b>Stream 1 (L+R) • {info_str}</b>",
            font=dict(size=14, color='white', family='Arial Black'),
            x=0.5,
            xanchor='center',
            y=0.98,
            yanchor='top'
        ),
        xaxis=dict(
            title=dict(text='<b>Time (seconds)</b>', font=dict(size=12, color='white')),
            showgrid=True,
            gridwidth=1,
            gridcolor='rgba(255,255,255,0.1)',
            zeroline=False,
            tickfont=dict(size=11, color='white'),
            color='white'
        ),
        yaxis=dict(
            title=dict(text='<b>Frequency (kHz)</b>', font=dict(size=12, color='white')),
            showgrid=True,
            gridwidth=1,
            gridcolor='rgba(255,255,255,0.1)',
            zeroline=False,
            tickvals=freq_labels_display,
            ticktext=[f'{f}' for f in freq_labels_display],
            tickfont=dict(size=11, color='white'),
            color='white'
        ),
        plot_bgcolor='#000000',
        paper_bgcolor='#000000',
        width=1200,
        height=700,
        margin=dict(l=70, r=100, t=80, b=60),
        hovermode='closest'
    )
    
    # Add annotation with copyright-like text
    fig.add_annotation(
        text="<i>Spectrogram - High-fidelity audio analysis</i>",
        xref="paper", yref="paper",
        x=0.05, y=0.02,
        showarrow=False,
        font=dict(size=10, color='rgba(255,255,255,0.6)'),
        xanchor='left'
    )
    
    return fig, spec_display, freqs_display, times

def save_and_show(fig, output_name="spectrogram.html"):
    """Save and show the figure"""
    fig.write_html(output_name)
    print(f"\n✓ Spectrogram saved to: {output_name}")
    fig.show()
    return fig

if __name__ == "__main__":
    # Try to load WAV file from common locations
    wav_paths = [
        "C:\\Users\\luisn\\OneDrive\\Escritorio\\LossLesso\\audio_sample.wav",
        "C:\\Users\\luisn\\Music\\sample.wav",
        None  # Use generated audio
    ]
    
    audio_file = None
    for path in wav_paths:
        if path and Path(path).exists():
            audio_file = path
            break
    
    print("=" * 70)
    print("SPEK-STYLE SPECTROGRAM VISUALIZER")
    print("=" * 70)
    
    # Generate spectrogram
    fig, spec, freqs, times = plot_spek_spectrogram(audio_file=audio_file)
    
    # Display
    save_and_show(fig, "spek_spectrogram.html")
    
    print("\n✓ Generation complete!")
    print(f"  - Frequency range: 0 - {freqs[-1]/1000:.1f} kHz")
    print(f"  - Time range: 0 - {times[-1]:.1f} seconds")
    print(f"  - Spectrogram shape: {spec.shape}")
