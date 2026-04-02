"""
Spek-style Spectrogram using Matplotlib (compact version)
"""

import numpy as np
import scipy.signal as signal
from scipy.io import wavfile
import matplotlib.pyplot as plt
import matplotlib.colors as mcolors
from pathlib import Path

def generate_sweep_audio(duration=60, sr=44100):
    """Generate a frequency sweep audio"""
    t = np.linspace(0, duration, int(sr * duration))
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
            audio = np.mean(audio, axis=1)
        if sr != sr_orig:
            num_samples = int(len(audio) * sr / sr_orig)
            audio = signal.resample(audio, num_samples)
        max_val = np.max(np.abs(audio))
        if max_val > 0:
            audio = audio / max_val * 0.7
        return audio, sr
    except Exception as e:
        print(f"Error: {e}. Using sweep.")
        return generate_sweep_audio(duration=60, sr=44100)

def compute_spectrogram(audio, sr, n_fft=2048, hop_length=512):
    """Compute spectrogram"""
    stft = signal.stft(audio, fs=sr, nperseg=n_fft, noverlap=n_fft-hop_length)
    freqs = stft[0]
    times = stft[1]
    magnitude = np.abs(stft[2])
    spec_db = 20 * np.log10(magnitude + 1e-9)
    spec_db = np.maximum(spec_db, spec_db.max() - 120)
    spec_normalized = (spec_db - spec_db.min()) / (spec_db.max() - spec_db.min())
    return spec_normalized, freqs, times, sr

def create_spek_cmap():
    """Create Spek-style colormap"""
    colors = ['#000000', '#1a0054', '#0033ff', '#00ccff', '#00ff00', 
              '#ffff00', '#ff6600', '#ff0000', '#ffffff']
    n_bins = 256
    cmap = mcolors.LinearSegmentedColormap.from_list('spek', colors, N=n_bins)
    return cmap

def plot_spek_spectrogram_matplotlib(audio_file=None):
    """Matplotlib version of Spek spectrogram"""
    
    # Load audio
    if audio_file and Path(audio_file).exists():
        audio, sr = load_audio(audio_file)
        info_str = f"{Path(audio_file).stem} - {sr/1000:.1f} kHz, 16 bit, 2 ch"
    else:
        audio, sr = generate_sweep_audio(duration=60, sr=44100)
        info_str = f"Demo Sweep - {sr/1000:.1f} kHz, 16 bit, 2 ch"
    
    # Compute spectrogram
    print(f"Computing spectrogram...")
    spec, freqs, times, sr_out = compute_spectrogram(audio, sr, n_fft=2048, hop_length=512)
    
    # Filter to 22 kHz
    max_freq_display = min(sr_out / 2, 22000)
    freq_mask = freqs <= max_freq_display
    spec_display = spec[:freq_mask.sum(), :]
    freqs_display = freqs[freq_mask]
    
    # Create figure
    fig, ax = plt.subplots(figsize=(15, 8), facecolor='#000000')
    ax.set_facecolor('#000000')
    
    # Plot heatmap
    im = ax.imshow(
        spec_display,
        aspect='auto',
        origin='lower',
        extent=[times[0], times[-1], freqs_display[0]/1000, freqs_display[-1]/1000],
        cmap=create_spek_cmap(),
        interpolation='bilinear'
    )
    
    # Set labels
    ax.set_xlabel('Time (seconds)', fontsize=12, color='white', fontweight='bold')
    ax.set_ylabel('Frequency (kHz)', fontsize=12, color='white', fontweight='bold')
    ax.set_title(f'Stream 1 (L+R) • {info_str}', fontsize=14, color='white', 
                 fontweight='bold', pad=20)
    
    # Styling
    ax.tick_params(colors='white', labelsize=11)
    ax.grid(True, alpha=0.1, color='white', linestyle='-', linewidth=0.5)
    
    # Set Y-axis ticks to match Spek
    freq_labels = [20, 50, 100, 200, 500, 1000, 2000, 5000, 10000, 15000, 20000]
    freq_labels_display = [f for f in freq_labels if f <= max_freq_display]
    ax.set_yticks(freq_labels_display)
    ax.set_yticklabels([f'{f}' for f in freq_labels_display])
    
    # Colorbar
    cbar = plt.colorbar(im, ax=ax, pad=0.02, fraction=0.046)
    cbar.set_label('dB', fontsize=12, color='white', fontweight='bold')
    cbar.ax.tick_params(colors='white', labelsize=11)
    cbar.ax.set_facecolor('#000000')
    plt.setp(cbar.ax.spines.values(), color='white', linewidth=0.5)
    
    # Add text annotation
    fig.text(0.06, 0.04, 'Spectrogram - High-fidelity audio analysis', 
             fontsize=10, color='white', style='italic', alpha=0.6)
    
    # Spine styling
    for spine in ax.spines.values():
        spine.set_color('white')
        spine.set_linewidth(1.5)
    
    plt.tight_layout()
    
    # Save
    output_file = 'spek_spectrogram_matplotlib.png'
    plt.savefig(output_file, dpi=150, facecolor='#000000', edgecolor='white', 
                bbox_inches='tight', pad_inches=0.1)
    print(f"✓ Saved: {output_file}")
    
    plt.show()
    return fig

if __name__ == "__main__":
    print("="*70)
    print("SPEK-STYLE SPECTROGRAM (MATPLOTLIB)")
    print("="*70)
    plot_spek_spectrogram_matplotlib()
    print("\n✓ Done!")
