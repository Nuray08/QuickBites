//
//  DemoOrderConfirmationView.swift
//  QuickBites
//
//  Created by Karakat Tursynbayeva on 11/15/26.
//

import Foundation

import SwiftUI

struct DemoOrderConfirmationView: View {
    @EnvironmentObject private var settings: AppSettings

    let order: QuickOrder

    var body: some View {
        ZStack {
            Color.darkBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {

                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(Color.accentCyan)

                    Text(settings.text("Order Created"))
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)

                    Text(settings.text("Your order was created successfully."))
                        .foregroundStyle(.gray)

                    Text(settings.text("No payment was charged."))
                        .font(.subheadline.bold())
                        .foregroundStyle(.orange)

                    VStack(spacing: 16) {
                        detailRow(
                            settings.text("Order Number"),
                            String(
                                format: "#%03d",
                                order.queueNumber
                            )
                        )

                        detailRow(
                            settings.text("Buffet"),
                            order.buffetName
                        )

                        detailRow(
                            settings.text("Pickup Code"),
                            order.pickupCode ?? settings.text("Not available")
                        )

                        detailRow(
                            settings.text("Pickup Time"),
                            order.pickupTime.formatted(
                                date: .abbreviated,
                                time: .shortened
                            )
                        )

                        detailRow(
                            settings.text("Order Status"),
                            settings.status(order.status)
                        )

                        detailRow(
                            settings.text("Payment Method"),
                            settings.text("Pay at Pickup")
                        )

                        detailRow(
                            settings.text("Payment Status"),
                            settings.status(order.paymentStatus)
                        )

                        detailRow(
                            settings.text("Total"),
                            order.total.formatted(
                                .currency(code: "KZT")
                            )
                        )
                    }
                    .padding(18)
                    .background(
                        Color.darkCard,
                        in: RoundedRectangle(
                            cornerRadius: 18
                        )
                    )

                    Text(
                        settings.text("This was a demo checkout. Please pay when collecting your order.")
                    )
                    .font(.footnote)
                    .foregroundStyle(.gray)
                    .multilineTextAlignment(.center)
                }
                .padding(20)
            }
        }
        .navigationTitle(settings.text("Order Confirmation"))
        .navigationBarBackButtonHidden()
    }

    private func detailRow(
        _ title: String,
        _ value: String
    ) -> some View {
        HStack(alignment: .top) {
            Text(title)
                .foregroundStyle(.gray)

            Spacer()

            Text(value)
                .foregroundStyle(.white)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }
}
