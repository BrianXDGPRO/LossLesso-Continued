package com.losslesso.app.losslesso

import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugins.GeneratedPluginRegistrant
import android.os.Handler
import android.os.Looper
import java.io.File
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
			extractor.release()
			return null
		}

		extractor.selectTrack(trackIndex)
		val mime = format.getString(MediaFormat.KEY_MIME) ?: run {
			extractor.release()
			return null
		}

		val codec = MediaCodec.createDecoderByType(mime)
		codec.configure(format, null, null, 0)
		codec.start()

		val sampleRate = if (format.containsKey(MediaFormat.KEY_SAMPLE_RATE)) {
			format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
		} else 44100
		val channels = if (format.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) {
			format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
		} else 2

		val outFile = File(cacheDir, "spek_decode_${System.currentTimeMillis()}.wav")
		val raf = RandomAccessFile(outFile, "rw")
		writeWavHeader(raf, sampleRate, channels, 16, 0)

		val bufferInfo = MediaCodec.BufferInfo()
		var inputDone = false
		var outputDone = false
		var totalPcmBytes = 0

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
			if (outIndex == MediaCodec.INFO_TRY_AGAIN_LATER) {
				// No output yet.
			} else if (outIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
				// Output format updated by codec.
			} else if (outIndex >= 0) {
				val outBuffer = codec.getOutputBuffer(outIndex)
				if (outBuffer != null && bufferInfo.size > 0) {
					outBuffer.position(bufferInfo.offset)
					outBuffer.limit(bufferInfo.offset + bufferInfo.size)
					val bytes = ByteArray(bufferInfo.size)
					outBuffer.get(bytes)
					raf.seek(raf.length())
					raf.write(bytes)
					totalPcmBytes += bytes.size
				}
				codec.releaseOutputBuffer(outIndex, false)
				if ((bufferInfo.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
					outputDone = true
				}
			}
		}

		codec.stop()
		codec.release()
		extractor.release()

		writeWavHeader(raf, sampleRate, channels, 16, totalPcmBytes)
		raf.close()

		return outFile.absolutePath
	}

	private fun writeWavHeader(file: RandomAccessFile, sampleRate: Int, channels: Int, bitsPerSample: Int, dataSize: Int) {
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
		header.putShort(1)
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
