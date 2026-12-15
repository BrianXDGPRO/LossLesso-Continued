package com.losslesso.app.losslesso

import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant
import java.io.BufferedOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.RandomAccessFile
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

private const val CHANNEL = "losslesso/decoder"

class MainActivity : FlutterActivity() {
	private val decodeExecutor: ExecutorService = Executors.newSingleThreadExecutor()

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)
		GeneratedPluginRegistrant.registerWith(flutterEngine)
		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
			if (call.method == "decodeToWav") {
				val inputPath = call.argument<String>("inputPath")
				if (inputPath.isNullOrBlank()) {
					result.error("bad_args", "inputPath requerido", null)
					return@setMethodCallHandler
				}

				decodeExecutor.execute {
					try {
						val output = decodeToWav(inputPath)
						Handler(Looper.getMainLooper()).post { result.success(output) }
					} catch (e: Exception) {
						Handler(Looper.getMainLooper()).post { result.error("decode_error", e.message, null) }
					}
				}
			} else {
				result.notImplemented()
			}
		}
	}

	override fun onDestroy() {
		super.onDestroy()
		decodeExecutor.shutdownNow()
	}

	private fun decodeToWav(inputPath: String): String? {
		val extractor = MediaExtractor()
		var codec: MediaCodec? = null
		var outFile: File? = null
		var bos: BufferedOutputStream? = null

		try {
			extractor.setDataSource(inputPath)

			var trackIndex = -1
			var format: MediaFormat? = null
			for (i in 0 until extractor.trackCount) {
				val f = extractor.getTrackFormat(i)
				val mime = f.getString(MediaFormat.KEY_MIME) ?: continue
				if (mime.startsWith("audio/")) {
					trackIndex = i
					format = f
					break
				}
			}

			if (trackIndex < 0 || format == null) {
				return null
			}

			extractor.selectTrack(trackIndex)
			val mime = format.getString(MediaFormat.KEY_MIME) ?: return null

			codec = MediaCodec.createDecoderByType(mime)
			codec.configure(format, null, null, 0)
			codec.start()

			var sampleRate = if (format.containsKey(MediaFormat.KEY_SAMPLE_RATE)) {
				format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
			} else 44100
			var channels = if (format.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) {
				format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
			} else 2
			var pcmEncoding = AudioFormat.ENCODING_PCM_16BIT
			if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && format.containsKey(MediaFormat.KEY_PCM_ENCODING)) {
				pcmEncoding = format.getInteger(MediaFormat.KEY_PCM_ENCODING)
			}

			outFile = File(cacheDir, "spek_decode_${System.currentTimeMillis()}.wav")
			bos = BufferedOutputStream(FileOutputStream(outFile), 64 * 1024)
			// Reserve 44 bytes for WAV header
			bos.write(ByteArray(44))

			val bufferInfo = MediaCodec.BufferInfo()
			var inputDone = false
			var outputDone = false
			var totalPcmBytes = 0L

			while (!outputDone) {
				if (!inputDone) {
					val inIndex = codec.dequeueInputBuffer(10_000)
					if (inIndex >= 0) {
						val inputBuffer = codec.getInputBuffer(inIndex)
						val sampleSize = if (inputBuffer != null) extractor.readSampleData(inputBuffer, 0) else -1
						if (sampleSize < 0) {
							codec.queueInputBuffer(inIndex, 0, 0, 0L, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
							inputDone = true
						} else {
							val pts = extractor.sampleTime
							codec.queueInputBuffer(inIndex, 0, sampleSize, pts, 0)
							extractor.advance()
						}
					}
				}

				val outIndex = codec.dequeueOutputBuffer(bufferInfo, 10_000)
				when {
					outIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
						val outFmt = codec.outputFormat
						if (outFmt.containsKey(MediaFormat.KEY_SAMPLE_RATE)) {
							sampleRate = outFmt.getInteger(MediaFormat.KEY_SAMPLE_RATE)
						}
						if (outFmt.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) {
							channels = outFmt.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
						}
						if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && outFmt.containsKey(MediaFormat.KEY_PCM_ENCODING)) {
							pcmEncoding = outFmt.getInteger(MediaFormat.KEY_PCM_ENCODING)
						}
					}
					outIndex >= 0 -> {
						val outBuffer = codec.getOutputBuffer(outIndex)
						if (outBuffer != null && bufferInfo.size > 0) {
							outBuffer.position(bufferInfo.offset)
							outBuffer.limit(bufferInfo.offset + bufferInfo.size)
							val bytes = ByteArray(bufferInfo.size)
							outBuffer.get(bytes)
							bos.write(bytes)
							totalPcmBytes += bytes.size
						}
						codec.releaseOutputBuffer(outIndex, false)
						if ((bufferInfo.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
							outputDone = true
						}
					}
				}
			}

			bos.flush()
			bos.close()
			bos = null

			val (audioFormatTag, bitsPerSample) = when (pcmEncoding) {
				AudioFormat.ENCODING_PCM_8BIT -> Pair(1, 8)
				AudioFormat.ENCODING_PCM_FLOAT -> Pair(3, 32)
				AudioFormat.ENCODING_PCM_24BIT_PACKED -> Pair(1, 24)
				AudioFormat.ENCODING_PCM_32BIT -> Pair(1, 32)
				else -> Pair(1, 16)
			}

			val safeDataSize = totalPcmBytes.coerceAtMost(0x7FFFFFFFL - 44L).toInt()
			RandomAccessFile(outFile, "rw").use { raf ->
				writeWavHeader(raf, audioFormatTag, sampleRate, channels, bitsPerSample, safeDataSize)
			}

			return outFile.absolutePath
		} catch (e: Exception) {
			try {
				bos?.close()
			} catch (_: Exception) {}
			outFile?.delete()
			throw e
		} finally {
			try {
				bos?.close()
			} catch (_: Exception) {}
			try {
				codec?.stop()
			} catch (_: Exception) {}
			try {
				codec?.release()
			} catch (_: Exception) {}
			try {
				extractor.release()
			} catch (_: Exception) {}
		}
	}

	private fun writeWavHeader(
		file: RandomAccessFile,
		audioFormatTag: Int,
		sampleRate: Int,
		channels: Int,
		bitsPerSample: Int,
		dataSize: Int,
	) {
		file.seek(0)
		val byteRate = sampleRate * channels * bitsPerSample / 8
		val blockAlign = channels * bitsPerSample / 8
		val totalDataLen = 36 + dataSize

		val header = ByteBuffer.allocate(44).order(ByteOrder.LITTLE_ENDIAN)
		header.put("RIFF".toByteArray())
		header.putInt(totalDataLen)
		header.put("WAVE".toByteArray())
		header.put("fmt ".toByteArray())
		header.putInt(16)
		header.putShort(audioFormatTag.toShort())
		header.putShort(channels.toShort())
		header.putInt(sampleRate)
		header.putInt(byteRate)
		header.putShort(blockAlign.toShort())
		header.putShort(bitsPerSample.toShort())
		header.put("data".toByteArray())
		header.putInt(dataSize)

		file.write(header.array())
	}
}
