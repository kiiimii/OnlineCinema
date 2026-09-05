<?php

namespace App\Controller;

use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;
use Symfony\Component\Security\Http\Authentication\AuthenticationUtils;
use App\Entity\Client;
use App\Repository\ClientRepository;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Component\PasswordHasher\Hasher\UserPasswordHasherInterface;

final class SecurityController extends AbstractController
{
    #[Route('/login', name: 'app_login')]
    public function login(AuthenticationUtils $authenticationUtils): Response
    {
        if ($this->getUser()) {
            return $this->redirectToRoute('app_profile');
        }

        $error = $authenticationUtils->getLastAuthenticationError();

        $lastUsername = $authenticationUtils->getLastUsername();

        return $this->render('security/login.html.twig', [
            'last_username' => $lastUsername,
            'error' => $error,
        ]);
    }

    #[Route('/logout', name: 'app_logout')]
    public function logout(): void
    {
        throw new \LogicException('This method can be blank - it will be intercepted by the logout key on your firewall.');
    }

    #[Route('/register', name: 'app_register', methods: ['GET', 'POST'])]
    public function register(
        Request $request,
        UserPasswordHasherInterface $passwordHasher,
        ClientRepository $clientRepository,
        EntityManagerInterface $entityManager
    ): Response {
        if ($this->getUser()) {
            return $this->redirectToRoute('app_profile');
        }

        if ($request->isMethod('POST')) {
            $fullName = $request->request->get('_fullname');
            $email = $request->request->get('_email');
            $password = $request->request->get('_password');
            $passwordConfirm = $request->request->get('_password_confirm');

            if (!$fullName || !$email || !$password || !$passwordConfirm) {
                $this->addFlash('error', 'Все поля обязательны для заполнения!');
                return $this->render('security/register.html.twig', [], new Response('', 422)); // 422 для turbo чтоб вызвать ререндер
            }

            if ($password !== $passwordConfirm) {
                $this->addFlash('error', 'Пароли не совпадают!');
                return $this->render('security/register.html.twig', [], new Response('', 422));
            }

            if (strlen($password) < 6) {
                $this->addFlash('error', 'Пароль должен быть не менее 6 символов!');
                return $this->render('security/register.html.twig', [], new Response('', 422));
            }

            $existingClient = $clientRepository->findOneBy(['email' => $email]);
            if ($existingClient) {
                $this->addFlash('error', 'Пользователь с таким Email уже существует!');
                return $this->render('security/register.html.twig', [], new Response('', 422));
            }

            $client = new Client();
            $client->setFullname($fullName);
            $client->setEmail($email);

            $hashedPassword = $passwordHasher->hashPassword(
                $client,
                $password
            );
            $client->setPassword($hashedPassword);

            $entityManager->persist($client);
            $entityManager->flush();

            $this->addFlash('success', 'Регистрация прошла успешно! Теперь вы можете войти под своими данными.');
            return $this->redirectToRoute('app_login');
        }

        return $this->render('security/register.html.twig');
    }
}
