//
//  OrderReceiptView.swift
//  QuickBites
//
//  Created by Karakat Tursynbayeva on 11/12/26.
//

import Foundation

import SwiftUI

struct OrderReceiptView: View {
    @EnvironmentObject private var settings: AppSettings
    let order: QuickOrder

    private var isPaid: Bool {
        order.paymentStatus == "PAID"
    }

    var body: some View {
        ZStack {
            Color.darkBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(.green)

                        Text("QuickBites")
                            .font(.largeTitle.bold())

                        Text(settings.text("Electronic Order Receipt"))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Divider()

                    VStack(spacing: 8) {
                        Text(settings.text("PICKUP CODE"))
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)

                        Text(order.pickupCode ?? settings.text("Unavailable"))
                            .font(.system(
                                size: 46,
                                weight: .bold,
                                design: .monospaced
                            ))

                        Text(
                            settings.text("Show this code to the buffet staff")
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    Divider()

                    VStack(spacing: 14) {
                        receiptRow(
                            settings.text("Buffet"),
                            order.buffetName
                        )

                        receiptRow(
                            settings.text("Customer"),
                            order.customerName ?? settings.text("Student")
                        )

                        receiptRow(
                            settings.text("Order Number"),
                            "#\(order.queueNumber)"
                        )

                        receiptRow(
                            settings.text("Order Date"),
                            order.orderedAt?.formatted(date: .abbreviated, time: .shortened) ?? settings.text("Not available")
                        )

                        receiptRow(
                            settings.text("Pickup Time"),
                            order.pickupTime.formatted(
                                date: .abbreviated,
                                time: .shortened
                            )
                        )

                        receiptRow(
                            settings.text("Order Status"),
                            settings.status(order.status)
                        )
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 14) {
                        Text(settings.text("ORDER ITEMS"))
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)

                        ForEach(
                            order.items,
                            id: \.mealId
                        ) { item in
                            receiptRow(
                                "\(item.mealName) × \(item.quantity)",
                                PriceFormat.tenge(item.lineTotal)
                            )
                        }
                    }

                    Divider()

                    receiptRow(
                        settings.text("Total"),
                        PriceFormat.tenge(order.total)
                    )
                    .font(.headline)

                    receiptRow(
                        settings.text("Payment"),
                        isPaid
                            ? settings.text("Paid")
                            : settings.text("Payment due at pickup")
                    )

                    Divider()

                    Text(
                        settings.text("This document confirms your order. It is not a fiscal receipt or proof of payment.")
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                }
                .padding(24)
                .foregroundStyle(.black)
                .background(
                    Color.white,
                    in: RoundedRectangle(
                        cornerRadius: 20
                    )
                )
                .padding(16)
            }
        }
        .navigationTitle(settings.text("Receipt"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func receiptRow(
        _ title: String,
        _ value: String
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(title)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .multilineTextAlignment(.trailing)
        }
    }
}
