package com.example.bookingservice.mapper;

import com.example.bookingservice.dto.request.BookingCreationRequest;
import com.example.bookingservice.model.Booking;
import com.example.bookingservice.model.BookingDetail;
import com.example.bookingservice.model.BookingPet;
import org.springframework.stereotype.Service;

import java.util.function.Function;
@Service
public class BookingMapper implements Function<BookingCreationRequest,Booking> {
    @Override
    public Booking apply(BookingCreationRequest bookingCreationRequest) {
        Booking booking=new Booking();
        booking.setCustomerName(bookingCreationRequest.customerName());
        booking.setCustomerPhone(bookingCreationRequest.customerPhone());
        booking.setSitterId(bookingCreationRequest.sitterId());
        booking.setCustomerNote(bookingCreationRequest.customerNote());
        for(var detail: bookingCreationRequest.details()){
            BookingDetail bookingDetail=new BookingDetail();
            bookingDetail.setBooking(booking);
            bookingDetail.setServiceType(detail.serviceType());
            bookingDetail.setServiceAddress(detail.serviceAddress());
            bookingDetail.setServiceDistrict(detail.serviceDistrict());
            bookingDetail.setServiceProvince(detail.serviceProvince());
            bookingDetail.setAddressNote(detail.addressNote());
            bookingDetail.setServiceStartAt(detail.serviceStartAt());
            bookingDetail.setServiceEndAt(detail.serviceEndAt());
            for(var pet: detail.pets()){
                BookingPet bookingPet=new BookingPet();
                bookingPet.setBooking(booking);
                bookingPet.setBookingDetail(bookingDetail);
                bookingPet.setPetId(pet.petId());
                bookingPet.setSpecialCareInstruction(pet.specialCareInstruction());
                bookingDetail.getPets().add(bookingPet);
            }
            booking.getDetails().add(bookingDetail);
        }
        return booking;
    }
}
