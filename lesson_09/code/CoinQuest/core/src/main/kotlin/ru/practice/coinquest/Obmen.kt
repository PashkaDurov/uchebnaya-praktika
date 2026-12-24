package ru.practice.coinquest

import java.net.*
import java.io.IOException
import kotlin.concurrent.thread

// Два локальных окна обмениваются только числом собранных монет.
class Obmen(val nomer: Int) : AutoCloseable {
    @Volatile var moi = 0
    @Volatile var chuzhie = -1
    @Volatile private var rabota = true
    private val potok = thread(isDaemon = true, name = "CoinQuest-$nomer") {
        try {
            val adres = InetAddress.getByName("127.0.0.1")
            DatagramSocket(29340 + nomer, adres).use { soket ->
                soket.soTimeout = 90
                val paket = DatagramPacket(ByteArray(2), 2)
                var vremya = 0L
                while (rabota) {
                    soket.send(DatagramPacket(byteArrayOf(moi.toByte()), 1, adres, 29343 - nomer))
                    try {
                        paket.length = 2
                        soket.receive(paket)
                        val chislo = paket.data[0].toInt()
                        if (paket.port == 29343 - nomer && paket.length == 1 && chislo in 0..Constants.TOTAL_COINS) {
                            chuzhie = chislo
                            vremya = System.nanoTime()
                        }
                    } catch (_: SocketTimeoutException) { }
                    if (System.nanoTime() - vremya > 1500000000L) chuzhie = -1
                    Thread.sleep(100)
                }
            }
        } catch (_: IOException) { chuzhie = -2 }
    }
    override fun close() { rabota = false }
}
