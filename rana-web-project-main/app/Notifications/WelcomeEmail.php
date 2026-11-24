<?php

namespace App\Notifications;

use Carbon\Carbon;
use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Notification;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Support\Facades\URL;
use App\Mail\EmailManager;
use Auth;
use App\Models\User;

class WelcomeEmail extends Notification
{
    use Queueable;
    private $name;

    public function __construct($name)
    {
        $this->name = $name;
    }

    public function via()
    {
        return ['mail'];
    }

    public function toMail()
    {

        $array['view'] = 'emails.verification';
        $array['subject'] = translate('Email Verification');
        $array['content'] = translate('Please click the button below to verify your email address.');
        $array['username'] = $this->name;

        return (new MailMessage)
            ->view('emails.welcome', ['array' => $array])
            ->subject(translate('Welcoming Email - ').env('APP_NAME'));
    }

    public function toArray($notifiable)
    {
        return [
            //
        ];
    }
}
