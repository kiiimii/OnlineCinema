<?php

namespace App\Controller;

use App\Entity\Orders;
use App\Entity\Ticket;
use App\Repository\TicketRepository;
use Dompdf\Dompdf;
use Dompdf\Options;
use Doctrine\ORM\EntityManagerInterface;
use Endroid\QrCode\QrCode; // Для генерации QR-кодов
use Endroid\QrCode\Writer\SvgWriter; 
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route; // Для Symfony 7

class TicketController extends AbstractController
{
    // Скачивание всех билетов одного заказа в одном PDF файле
    #[Route('/order/{id}/pdf', name: 'app_order_pdf')]
    public function downloadOrderPdf(Orders $order, TicketRepository $ticketRepository): Response
    {
        // 1. Безопасность: проверяем, что заказ принадлежит текущему вошедшему пользователю
        $client = $this->getUser();
        if (!$client || $order->getClient() !== $client) {
            throw $this->createAccessDeniedException('Вы не можете скачать эти билеты.');
        }

        // 2. Получаем все билеты этого заказа
        $tickets = $ticketRepository->findBy(['order' => $order]);
        if (empty($tickets)) {
            throw $this->createNotFoundException('Билеты для этого заказа не найдены.');
        }

        // 3. Генерируем QR-коды для каждого билета
        $writer = new SvgWriter();
        $qrCodes = [];

        foreach ($tickets as $ticket) {
            // Формируем уникальную ссылку для сканирования контролером
            $verifyUrl = sprintf(
                'https://localhost/ticket/%d/verify/%s',
                $ticket->getId(),
                trim($ticket->getQrcode())
            );

            // Создаем QR-код (используем правильный конструктор "new") [1.1.8]
            $qrCode = new QrCode($verifyUrl);
            
            // Сохраняем QR-код в виде Base64-картинки для вставки в HTML
            $qrCodes[$ticket->getId()] = $writer->write($qrCode)->getDataUri();
        }

        // 4. Настраиваем опции Dompdf (Dejavu Sans для поддержки кириллицы)
        $pdfOptions = new Options();
        $pdfOptions->set('defaultFont', 'DejaVu Sans');

        $dompdf = new Dompdf($pdfOptions);

        // 5. Рендерим HTML-шаблон, передавая билеты и готовые QR-коды
        $html = $this->renderView('ticket/pdf.html.twig', [
            'tickets' => $tickets,
            'order' => $order,
            'qrCodes' => $qrCodes,
        ]);

        $dompdf->loadHtml($html);
        $dompdf->setPaper('A6', 'portrait'); // Компактный размер билета
        $dompdf->render();

        // 6. Получаем бинарные данные PDF и отдаем их серверу через Response (совместимо с FrankenPHP) [2]
        $pdfContent = $dompdf->output(); // [2]

        return new Response(
            $pdfContent,
            200,
            [
                'Content-Type' => 'application/pdf',
                'Content-Disposition' => sprintf('attachment; filename="order-%d-tickets.pdf"', $order->getId()),
            ]
        );
    }

    // Роут верификации билета (сканирует контролер своим телефоном)
    #[Route('/ticket/{id}/verify/{qrcode}', name: 'app_ticket_verify')]
    public function verifyTicket(
        Ticket $ticket, 
        string $qrcode, 
        EntityManagerInterface $entityManager
    ): Response {
        // 1. Проверяем валидность кода (защита от подделки ссылки)
        if (trim($ticket->getQrcode()) !== trim($qrcode)) {
            return $this->render('ticket/verify.html.twig', [
                'success' => false,
                'message' => 'Внимание! Билет недействителен (код верификации подделан или устарел).',
                'ticket' => null
            ]);
        }

        // 2. Проверяем статус (защита от повторного входа по одному билету)
        if ($ticket->getStatus() === 'checked_in') {
            return $this->render('ticket/verify.html.twig', [
                'success' => false,
                'message' => 'Внимание! Этот билет УЖЕ БЫЛ ИСПОЛЬЗОВАН ранее для входа в зал.',
                'ticket' => $ticket
            ]);
        }

        // 3. Гасим билет (меняем статус на checked_in), чтобы по нему нельзя было пройти во второй раз
        $ticket->setStatus('checked_in');
        $entityManager->flush();

        return $this->render('ticket/verify.html.twig', [
            'success' => true,
            'message' => 'Билет успешно проверен! Проход в зал разрешен.',
            'ticket' => $ticket
        ]);
    }
}